import { test } from "node:test";
import assert from "node:assert/strict";
import { authPaths, navigate, parseAuth, parsePublic, parseRoute, routePath, tabs } from "./route.ts";
import type { Route } from "./route.ts";

test("only dashboard paths are routed", () => {
  assert.equal(parseRoute("/", ""), null);
  assert.equal(parseRoute("/dashboards", ""), null);
  assert.equal(parseRoute("/elsewhere", ""), null);
  assert.deepEqual(parseRoute("/dashboard/links/extra/deeper", ""), {
    tab: "Home",
    link: "",
  });
});

test("dashboard pages parse and round trip for every tab", () => {
  for (const tab of tabs) {
    const route: Route = { tab, link: "" };
    assert.deepEqual(parseRoute(routePath(route), ""), route);
  }
  assert.deepEqual(parseRoute("/dashboard", ""), { tab: "Home", link: "" });
  assert.deepEqual(parseRoute("/dashboard/links", ""), {
    tab: "Links",
    link: "",
  });
  assert.equal(routePath({ tab: "Home", link: "" }), "/dashboard");
  assert.equal(routePath({ tab: "Links", link: "" }), "/dashboard/links");
  assert.equal(routePath({ tab: "Activity", link: "" }), "/dashboard/activity");
  assert.equal(routePath({ tab: "API", link: "" }), "/dashboard/api");
  assert.deepEqual(parseRoute("/dashboard/api", ""), { tab: "API", link: "" });
  assert.equal(routePath({ tab: "MCP", link: "" }), "/dashboard/mcp");
  assert.equal(routePath({ tab: "Settings", link: "" }), "/dashboard/settings");
});

test("one trailing slash is ignored", () => {
  assert.deepEqual(parseRoute("/dashboard/", ""), { tab: "Home", link: "" });
  assert.deepEqual(parseRoute("/dashboard/links/", ""), {
    tab: "Links",
    link: "",
  });
  assert.equal(parseRoute("/dashboard//", "")?.tab, "Home");
});

test("unknown and deeper dashboard paths show Home", () => {
  assert.deepEqual(parseRoute("/dashboard/nope", ""), {
    tab: "Home",
    link: "",
  });
  assert.deepEqual(parseRoute("/dashboard/constructor", ""), {
    tab: "Home",
    link: "",
  });
  assert.deepEqual(parseRoute("/dashboard/links/extra/deeper", ""), {
    tab: "Home",
    link: "",
  });
  assert.deepEqual(parseRoute("/dashboard/Links", ""), {
    tab: "Home",
    link: "",
  });
});

test("every link has its own page", () => {
  const route: Route = { tab: "Links", link: "abc_1-Z" };
  assert.equal(routePath(route), "/dashboard/links/abc_1-Z");
  assert.deepEqual(parseRoute("/dashboard/links/abc_1-Z", ""), route);
  assert.deepEqual(parseRoute("/dashboard/links/abc_1-Z/", ""), route);
  for (const bad of ["ab", "a".repeat(41), "bad.link", "abc%20def"])
    assert.equal(parseRoute("/dashboard/links/" + bad, "")?.tab, "Home");
});

test("old Analytics addresses still work", () => {
  assert.deepEqual(parseRoute("/dashboard/analytics", ""), {
    tab: "Home",
    link: "",
  });
  assert.deepEqual(parseRoute("/dashboard/analytics", "?link=abc_1-Z"), {
    tab: "Links",
    link: "abc_1-Z",
  });
  assert.equal(parseRoute("/dashboard/analytics", "?link=a/b")?.tab, "Home");
});

test("only Activity reads the link query, when it is valid", () => {
  const route: Route = { tab: "Activity", link: "abc_1-Z" };
  assert.equal(routePath(route), "/dashboard/activity?link=abc_1-Z");
  assert.deepEqual(parseRoute("/dashboard/activity", "?link=abc_1-Z"), route);
  for (const bad of ["ab", "a".repeat(41), "bad/link", "bad.link", "abc def"])
    assert.equal(
      parseRoute("/dashboard/activity", "?link=" + encodeURIComponent(bad))
        ?.link,
      "",
    );
  for (const tab of ["Home", "Links", "API", "MCP", "Settings"] as const)
    assert.equal(
      parseRoute(routePath({ tab, link: "" }), "?link=abc")?.link,
      "",
    );
  assert.equal(routePath({ tab: "Home", link: "abc" }), "/dashboard");
  assert.equal(routePath({ tab: "API", link: "abc" }), "/dashboard/api");
});

test("log in and sign up have their own addresses", () => {
  assert.equal(parseAuth("/login"), "login");
  assert.equal(parseAuth("/signup"), "register");
  for (const path of ["/", "/dashboard", "/login/extra"])
    assert.equal(parseAuth(path), null);
  for (const path of Object.values(authPaths))
    assert.equal(parseRoute(path, ""), null);
});

test("navigate pushes, replaces and ignores the current path", () => {
  const original = Object.getOwnPropertyDescriptor(globalThis, "window");
  const calls: Array<{ method: string; url: string }> = [];
  const location = { pathname: "/dashboard", search: "" };
  const update = (url: string) => {
    const parsed = new URL(url, "http://example.org");
    location.pathname = parsed.pathname;
    location.search = parsed.search;
  };
  const fakeWindow = {
    location,
    history: {
      pushState(_state: unknown, _title: string, url: string) {
        calls.push({ method: "push", url });
        update(url);
      },
      replaceState(_state: unknown, _title: string, url: string) {
        calls.push({ method: "replace", url });
        update(url);
      },
    },
  };
  Object.defineProperty(globalThis, "window", {
    value: fakeWindow,
    configurable: true,
    writable: true,
  });
  try {
    navigate("/dashboard");
    assert.deepEqual(calls, []);

    navigate("/dashboard/links");
    assert.deepEqual(calls, [{ method: "push", url: "/dashboard/links" }]);
    assert.equal(location.pathname, "/dashboard/links");

    navigate("/dashboard/activity?link=abc", true);
    assert.deepEqual(calls, [
      { method: "push", url: "/dashboard/links" },
      { method: "replace", url: "/dashboard/activity?link=abc" },
    ]);
    assert.equal(location.search, "?link=abc");

    navigate("/dashboard/activity?link=abc");
    assert.equal(calls.length, 2);
  } finally {
    if (original) Object.defineProperty(globalThis, "window", original);
    else delete (globalThis as { window?: unknown }).window;
  }
});

test("public pages have their own addresses", () => {
  assert.equal(parsePublic("/forgot"), "forgot");
  assert.equal(parsePublic("/reset"), "reset");
  assert.equal(parsePublic("/report"), "report");
  assert.equal(parsePublic("/privacy"), "privacy");
  for (const path of ["/", "/login", "/privacy/x", "/toString"])
    assert.equal(parsePublic(path), null, path);
});
