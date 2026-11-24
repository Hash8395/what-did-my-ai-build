const test = require("node:test");
const assert = require("node:assert/strict");
const app = require("../src/server");
const db = require("../src/db");

async function withServer(fn) {
  const server = app.listen(0);
  const { port } = server.address();
  try {
    await fn(`http://127.0.0.1:${port}`);
  } finally {
    server.close();
  }
}

test.beforeEach(() => db.reset());

test("GET /health returns ok", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/health`);
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), { ok: true });
  });
});

test("POST /tasks creates a task", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/tasks`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ title: "write the demo" }),
    });
    assert.equal(res.status, 201);
    const body = await res.json();
    assert.equal(body.title, "write the demo");
    assert.equal(body.done, false);
  });
});

test("POST /tasks rejects an empty title", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/tasks`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ title: "   " }),
    });
    assert.equal(res.status, 400);
  });
});

test("GET /tasks lists created tasks", async () => {
  await withServer(async (base) => {
    await fetch(`${base}/tasks`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ title: "a" }),
    });
    const res = await fetch(`${base}/tasks`);
    const body = await res.json();
    assert.equal(body.length, 1);
    assert.equal(body[0].title, "a");
  });
});
