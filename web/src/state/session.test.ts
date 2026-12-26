import { test } from "node:test";
import assert from "node:assert/strict";
import { useStore } from "./store.ts";
import { shorten } from "./links.ts";
import { logout } from "./session.ts";

const link = { code: "first", url: "https://example.org/private" };

for (const status of [201, 401]) {
  test(`late ${status} after logout cannot restore or retry a private link`, async (t) => {
    useStore.setState({
      email: "alice@example.org",
      accessToken: "old",
      links: [],
    });
    const pending = Promise.withResolvers<Response>();
    const paths: string[] = [];
    t.mock.method(globalThis, "fetch", async (path: string) => {
      paths.push(path);
      if (path === "/api/logout") return new Response(null, { status: 204 });
      if (path === "/api/links") return pending.promise;
      throw new Error("Unexpected request");
    });

    const creating = shorten({ url: link.url });
    await logout();
    pending.resolve(
      Response.json(status === 201 ? link : { error: "Expired" }, { status }),
    );
    await creating.catch((error) => assert.equal(error.status, 401));

    assert.deepEqual(paths, ["/api/links", "/api/logout"]);
    assert.deepEqual(useStore.getState().links, []);
    assert.equal(useStore.getState().email, null);
  });
}

test("the active guest still receives their short link", async (t) => {
  useStore.setState({ email: null, accessToken: null, links: [] });
  t.mock.method(globalThis, "fetch", async () =>
    Response.json(link, { status: 201 }),
  );
  await shorten({ url: link.url });
  assert.deepEqual(useStore.getState().links, [link]);
});

test("an expired token is refreshed once for the current user", async (t) => {
  const email = "alice@example.org";
  useStore.setState({ email, accessToken: "expired", links: [] });
  const paths: string[] = [];
  t.mock.method(
    globalThis,
    "fetch",
    async (path: string, options: { headers: Record<string, string> }) => {
      paths.push(path);
      if (path === "/api/refresh")
        return Response.json({ email, accessToken: "new" });
      if (paths.length === 1)
        return Response.json({ error: "Expired" }, { status: 401 });
      assert.equal(options.headers.Authorization, "Bearer new");
      return Response.json(link, { status: 201 });
    },
  );
  await shorten({ url: link.url });
  assert.deepEqual(paths, ["/api/links", "/api/refresh", "/api/links"]);
  assert.deepEqual(useStore.getState().links, [link]);
});
