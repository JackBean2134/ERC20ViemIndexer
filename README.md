# ERC20 Viem Indexer

使用 **Viem** + **SQLite** 索引链上 ERC20 Token 的 `Transfer` 事件，提供 RESTful API 查询接口和 Web 前端页面。

## 项目架构

```
ERC20ViemIndexer/
├── src/                          # Solidity 合约
│   ├── BaseERC20.sol             # 自定义 ERC20 代币（支持 transferWithCallback）
│   ├── IERC20TokensReceived.sol  # 回调接口
│   ├── TokenBank.sol             # 代币银行（存/取款）
│   └── TokenBankV2.sol           # 代币银行 V2（通过回调自动存款）
├── script/
│   ├── Deploy.s.sol              # 部署脚本（部署 BaseERC20 + TokenBankV2）
│   └── SimTransfer.s.sol         # 模拟转账脚本（2 笔转账交易）
└── erc20-indexer-viem-sqlite/    # 链下索引器 + Web 服务
    ├── src/
    │   ├── index.ts              # 入口：Hono HTTP 服务 + RESTful API
    │   ├── indexer.ts            # Viem 轮询索引器，监听 Transfer 事件
    │   ├── db.ts                 # SQLite 数据库操作（存储/查询转账记录）
    │   └── types.ts              # TypeScript 类型定义
    └── public/
        └── index.html            # 前端查询页面
```

## 技术栈

| 层       | 技术                          |
| -------- | ----------------------------- |
| 智能合约 | Solidity 0.8.24 + Foundry     |
| 本地链   | Anvil（chainId 31337）        |
| 链上交互 | Viem                          |
| 数据库   | SQLite（better-sqlite3）      |
| Web 框架 | Hono + @hono/node-server      |
| 前端     | 原生 HTML / JS                |
| 运行时   | Node.js + tsx                 |

## 合约说明

- **BaseERC20**：自定义 ERC20 代币，名称 `MyToken`，符号 `MT`，部署时铸造 10,000 枚。额外实现 `transferWithCallback()`，在转账后调用接收方的 `tokensReceived()` 回调
- **TokenBankV2**：代币银行合约，实现了 `IERC20TokensReceived` 接口，通过 `transferWithCallback` 自动触发回调存款，无需提前 `approve`

## 模拟转账

`SimTransfer.s.sol` 脚本模拟了 **2 笔转账交易**（加上部署时的 mint，链上共产生 3 个 Transfer 事件）：

| # | 类型                   | From  | To         | 数量    |
| - | ---------------------- | ----- | ---------- | ------- |
| 1 | `transfer`             | Alice | Bob        | 100 MT  |
| 2 | `transferWithCallback` | Alice | TokenBankV2| 200 MT  |

## 快速开始

### 前置要求

- [Node.js](https://nodejs.org/) >= 18
- [Foundry](https://book.getfoundry.sh/getting-started/installation)（forge、anvil）

### 1. 克隆项目

```bash
git clone https://github.com/JackBean2134/ERC20ViemIndexer.git
cd ERC20ViemIndexer
```

### 2. 安装依赖

```bash
# 安装 Foundry 子模块
forge install

# 安装 Node.js 依赖
cd erc20-indexer-viem-sqlite
npm install
cd ..
```

### 3. 配置环境变量

```bash
# 根目录（合约部署用）
cp .env.example .env

# 索引器
cp erc20-indexer-viem-sqlite/.env.example erc20-indexer-viem-sqlite/.env
```

### 4. 启动本地链

```bash
anvil
```

### 5. 部署合约 & 模拟转账

新开一个终端：

```bash
# 部署 BaseERC20 + TokenBankV2
forge script script/Deploy.s.sol --rpc-url http://127.0.0.1:8545 --broadcast

# 模拟 2 笔转账
forge script script/SimTransfer.s.sol --rpc-url http://127.0.0.1:8545 --broadcast
```

### 6. 启动索引器 & Web 服务

```bash
cd erc20-indexer-viem-sqlite
npm run dev
```

服务启动后：
- **前端页面**：http://localhost:3000
- **API 接口**：http://localhost:3000/api/transfers/:address

## API 接口

### 查询地址的转账记录

```
GET /api/transfers/:address
```

**请求示例：**

```bash
curl http://localhost:3000/api/transfers/0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
```

**响应示例：**

```json
{
  "code": 0,
  "data": [
    {
      "id": 1,
      "block_number": "2",
      "tx_hash": "0xb67ee32ac483f772f25106eed52d49712b6f1e4a1a41e84d1ac4f37a942a773b",
      "from_addr": "0xf39fd6e51aad88f6f4ce6ab8827279cfffb92266",
      "to_addr": "0x1d96f2f6bef1202e4ce1ff6dad0c2cb002861d3e",
      "value": "100000000000000000000",
      "timestamp": "1794578813"
    }
  ]
}
```

**错误响应：**

```json
{ "code": 400, "msg": "invalid address" }
```

## 前端截图
<img width="1915" height="828" alt="image" src="https://github.com/user-attachments/assets/7eb63091-ef66-4db8-bba4-1ed388393035" />



在浏览器中输入钱包地址即可查询该地址的所有转账记录，支持区分"普通转账"和"存入 BankV2"两种交易类型。

## License

MIT
