import Database from "better-sqlite3";
import dotenv from "dotenv";
import { TransferEvent } from "./types.js";
dotenv.config();

const dbPath = process.env.SQLITE_FILE || "./indexer.db";
const db = new Database(dbPath);

// 开启WAL，提升并发
db.pragma("journal_mode = WAL");

// 初始化表 + 索引
export function initDB() {
    db.exec(`
    CREATE TABLE IF NOT EXISTS erc20_transfers (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      block_number TEXT NOT NULL,
      tx_hash TEXT NOT NULL UNIQUE,
      from_addr TEXT NOT NULL,
      to_addr TEXT NOT NULL,
      value TEXT NOT NULL,
      timestamp TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS idx_from ON erc20_transfers(from_addr);
    CREATE INDEX IF NOT EXISTS idx_to ON erc20_transfers(to_addr);
  `);
}

// 插入转账记录，tx_hash唯一冲突直接跳过
export function insertTransfer(evt: TransferEvent) {
    const stmt = db.prepare(`
    INSERT OR IGNORE INTO erc20_transfers 
    (block_number, tx_hash, from_addr, to_addr, value, timestamp)
    VALUES (?, ?, ?, ?, ?, ?)
  `);
    stmt.run(
        evt.blockNumber.toString(),
        evt.transactionHash,
        evt.from.toLowerCase(),
        evt.to.toLowerCase(),
        evt.value.toString(),
        evt.timestamp.toString()
    );
}

// 查询地址相关转账记录（from 或者 to）
export function getTransfersByAddress(address: string) {
    const stmt = db.prepare(`
    SELECT * FROM erc20_transfers
    WHERE from_addr = ? OR to_addr = ?
    ORDER BY block_number DESC
  `);
    return stmt.all(address.toLowerCase(), address.toLowerCase());
}

export default db;
