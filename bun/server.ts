const PORT = process.env.PORT || 3002;

Bun.serve({
  port: Number(PORT),
  fetch(req) {
    const url = new URL(req.url);
    if (url.pathname === "/health") {
      return Response.json({ status: "ok", runtime: "bun", pid: process.pid, ts: Date.now() });
    }
    if (url.pathname === "/work") {
      const payload = { id: Math.random().toString(36).slice(2), items: Array.from({ length: 10 }, (_, i) => ({ key: `k${i}`, value: Math.random() })) };
      return Response.json(payload);
    }
    return new Response("not found", { status: 404 });
  },
});

console.log(`bun ready :${PORT} pid=${process.pid}`);
