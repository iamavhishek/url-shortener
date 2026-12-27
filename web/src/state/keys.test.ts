import { test } from "node:test";
import assert from "node:assert/strict";
import { useStore } from "./store.ts";
import { addKey, loadKeys, removeKey } from "./keys.ts";
import { logout } from "./session.ts";
import type { ApiKey, NewApiKey } from "../types.ts";

const record: ApiKey = {
  id: 7,
  name: "Deploy",
  prefix: "snip_abcdefg",
  kind: "api",
  access: "read",
  created: "2024-01-01T00:00:00.000Z",
  lastUsed: null,
};

const added: ApiKey = {
  ...record,
  id: 8,
  name: "CI",
};

const secret = "snip_abcdefg_secret";
const created: NewApiKey = { ...added, key: secret };

test("loadKeys stores the loaded keys", async (t) => {
  useStore.setState({
    accessToken: "token",
    email: "alice@example.org",
    keys: null,
  });
  t.mock.method(
    globalThis,
    "fetch",
    async (path: string, options: { headers: Record<string, string> }) => {
      assert.equal(path, "/api/keys");
      assert.equal(options.headers.Authorization, "Bearer token");
      return Response.json([record]);
    },
  );
  await loadKeys();
  assert.deepEqual(useStore.getState().keys, [record]);
});

test("addKey returns the secret once and never stores it", async (t) => {
  useStore.setState({
    accessToken: "token",
    email: "alice@example.org",
    keys: [record],
  });
  t.mock.method(
    globalThis,
    "fetch",
    async (_path: string, options: { body: string }) => {
      assert.deepEqual(JSON.parse(options.body), {
        kind: "mcp",
        name: "CI",
        access: "read",
      });
      return Response.json(created, { status: 201 });
    },
  );
  const result = await addKey("mcp", "CI", "read");
  assert.equal(result, secret);
  const keys = useStore.getState().keys ?? [];
  assert.deepEqual(keys, [added, record]);
  assert.ok(!("key" in keys[0]));
  assert.ok(!JSON.stringify(useStore.getState()).includes(secret));
});

test("late addKey after logout returns null and keeps the secret out of the store", async (t) => {
  useStore.setState({
    accessToken: "old",
    email: "alice@example.org",
    keys: [record],
  });
  const pending = Promise.withResolvers<Response>();
  t.mock.method(globalThis, "fetch", async (path: string) => {
    if (path === "/api/logout") return new Response(null, { status: 204 });
    if (path === "/api/keys") return pending.promise;
    throw new Error("Unexpected request");
  });

  const adding = addKey("mcp", "CI", "read");
  await logout();
  pending.resolve(Response.json(created, { status: 201 }));
  assert.equal(await adding, null);
  assert.equal(useStore.getState().keys, null);
  assert.ok(!JSON.stringify(useStore.getState()).includes(secret));
});

test("late loadKeys after logout does not restore keys", async (t) => {
  useStore.setState({
    accessToken: "old",
    email: "alice@example.org",
    keys: [record],
  });
  const pending = Promise.withResolvers<Response>();
  t.mock.method(globalThis, "fetch", async (path: string) => {
    if (path === "/api/logout") return new Response(null, { status: 204 });
    if (path === "/api/keys") return pending.promise;
    throw new Error("Unexpected request");
  });

  const loading = loadKeys();
  await logout();
  pending.resolve(Response.json([record]));
  await loading;
  assert.equal(useStore.getState().keys, null);
});

test("late removeKey after logout cannot change the next session", async (t) => {
  useStore.setState({
    accessToken: "old",
    email: "alice@example.org",
    keys: [added, record],
  });
  const pending = Promise.withResolvers<Response>();
  t.mock.method(globalThis, "fetch", async (path: string) => {
    if (path === "/api/logout") return new Response(null, { status: 204 });
    if (path === "/api/keys/8") return pending.promise;
    throw new Error("Unexpected request");
  });

  const removing = removeKey(8);
  await logout();
  pending.resolve(new Response(null, { status: 204 }));
  await removing;
  assert.equal(useStore.getState().keys, null);
});

test("removeKey deletes the key from the store", async (t) => {
  useStore.setState({
    accessToken: "token",
    email: "alice@example.org",
    keys: [added, record],
  });
  const calls: string[] = [];
  t.mock.method(
    globalThis,
    "fetch",
    async (path: string, options: { method: string }) => {
      calls.push(options.method + " " + path);
      return new Response(null, { status: 204 });
    },
  );
  await removeKey(8);
  assert.deepEqual(calls, ["DELETE /api/keys/8"]);
  assert.deepEqual(useStore.getState().keys, [record]);
});

test("an expired session clears keys", async (t) => {
  useStore.setState({
    accessToken: "expired",
    email: "alice@example.org",
    keys: [record],
  });
  t.mock.method(globalThis, "fetch", async () =>
    Response.json({ error: "Expired" }, { status: 401 }),
  );
  await loadKeys().catch((error) => assert.equal(error.status, 401));
  assert.equal(useStore.getState().keys, null);
});
