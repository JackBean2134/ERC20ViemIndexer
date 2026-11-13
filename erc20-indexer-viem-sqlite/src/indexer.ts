import { createPublicClient, http, parseAbi } from "viem";
import { TransferEvent } from "./types.js";
import { insertTransfer } from "./db.js";
import dotenv from "dotenv";
dotenv.config();

const RPC_URL = process.env.RPC_URL!;
const TOKEN_ADDR = process.env.ERC20_TOKEN_ADDRESS as `0x${string}`;
const POLL_INTERVAL = Number(process.env.POLL_INTERVAL || 3000);
const START_BLOCK = BigInt(process.env.START_BLOCK || 0);

const abi = parseAbi([
    "event Transfer(address indexed from, address indexed to, uint256 value)"
]);

const publicClient = createPublicClient({
    transport: http(RPC_URL)
});

let lastIndexedBlock = START_BLOCK;

export async function startIndexer() {
    console.log("✅ SQLite Indexer started, token:", TOKEN_ADDR);
    loop();
}

async function loop() {
    try {
        const latestBlock = await publicClient.getBlockNumber();
        if (latestBlock <= lastIndexedBlock) {
            setTimeout(loop, POLL_INTERVAL);
            return;
        }

        console.log(`scan blocks [${lastIndexedBlock + 1n}, ${latestBlock}]`);

        const logs = await publicClient.getLogs({
            address: TOKEN_ADDR,
            event: abi[0],
            fromBlock: lastIndexedBlock + 1n,
            toBlock: latestBlock
        });

        for (const log of logs) {
            const block = await publicClient.getBlock({ blockNumber: log.blockNumber! });
            const evt: TransferEvent = {
                blockNumber: log.blockNumber!,
                transactionHash: log.transactionHash!,
                from: log.args.from!,
                to: log.args.to!,
                value: log.args.value!,
                timestamp: block.timestamp
            };
            console.log("📥 found transfer:", evt);
            insertTransfer(evt);
        }

        lastIndexedBlock = latestBlock;
    } catch (err) {
        console.error("indexer error:", err);
    } finally {
        setTimeout(loop, POLL_INTERVAL);
    }
}
