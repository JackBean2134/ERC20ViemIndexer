export type TransferEvent = {
    id?: number;
    blockNumber: bigint;
    transactionHash: string;
    from: string;
    to: string;
    value: bigint;
    timestamp: bigint;
};
