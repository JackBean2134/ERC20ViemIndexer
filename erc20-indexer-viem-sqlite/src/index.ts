import { Hono } from "hono";
import { serve } from "@hono/node-server";
import { cors } from "hono/cors";
import { serveStatic } from "@hono/node-server/serve-static";
import { initDB, getTransfersByAddress } from "./db.js";
import { startIndexer } from "./indexer.js";

const app = new Hono();
app.use("*", cors());

// 托管 public 静态页面，访问根路径直接打开 index.html
app.use("/*", serveStatic({ root: "./public" }));

// 查询接口
app.get("/api/transfers/:address", async (c) => {
    const address = c.req.param("address");
    if (!/^0x[a-fA-F0-9]{40}$/.test(address)) {
        return c.json({ code: 400, msg: "invalid address" }, 400);
    }
    const rows = await getTransfersByAddress(address);
    return c.json({ code: 0, data: rows });
});

async function main() {
    await initDB();
    await startIndexer();
    const port = 3000;
    serve({
        fetch: app.fetch,
        port
    });
    console.log(`✅ 服务启动：http://localhost:${port}`);
    console.log(`👉 前端页面地址：http://localhost:${port}`);
}

main().catch(console.error);
