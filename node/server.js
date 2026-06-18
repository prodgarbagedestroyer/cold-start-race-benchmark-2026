const http = require("http");

const PORT = process.env.PORT || 3001;

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok", runtime: "node", pid: process.pid, ts: Date.now() }));
    return;
  }
  if (req.url === "/work") {
    const payload = { id: Math.random().toString(36).slice(2), items: Array.from({ length: 10 }, (_, i) => ({ key: `k${i}`, value: Math.random() })) };
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify(payload));
    return;
  }
  res.writeHead(404);
  res.end("not found");
});

server.listen(PORT, () => {
  console.log(`node ready :${PORT} pid=${process.pid}`);
});
