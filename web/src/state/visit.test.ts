import { test } from "node:test";
import assert from "node:assert/strict";
import { nextVisit, withNewLink } from "./visit.ts";
import type { Link, VisitRecord } from "../types.ts";

const minute = 60 * 1000;
const link = (code: string, clicks: number): Link => ({
  code,
  url: "https://example.org/" + code,
  clicks,
  created: "2024-01-01T00:00:00.000Z",
  daily: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, clicks],
  blocked: false,
});

test("first visit records the baseline without news", () => {
  const now = 1_000_000;
  const { record, news } = nextVisit(null, [link("a", 5)], now);
  assert.deepEqual(record, {
    at: now,
    baseline: { a: 5 },
    baselineAt: 0,
    latest: { a: 5 },
  });
  assert.equal(news, null);
});

test("all-new links count as a first visit", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { old: 5 },
    baselineAt: 0,
    latest: { old: 5 },
  };
  const { record, news } = nextVisit(stored, [link("new", 3)], 2000);
  assert.equal(news, null);
  assert.deepEqual(record.baseline, { new: 3 });
  assert.deepEqual(record.latest, { new: 3 });
  assert.equal(record.baselineAt, 0);
  assert.equal(record.at, 2000);
});

test("a reload within 30 minutes keeps the first-visit baseline and hides news", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { a: 5 },
    baselineAt: 0,
    latest: { a: 5 },
  };
  const { record, news } = nextVisit(stored, [link("a", 8)], 1000 + 10 * minute);
  assert.equal(news, null);
  assert.deepEqual(record.baseline, { a: 5 });
  assert.equal(record.baselineAt, 0);
  assert.deepEqual(record.latest, { a: 8 });
  assert.equal(record.at, 1000 + 10 * minute);
});

test("exactly 30 minutes is still the same visit", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { a: 5 },
    baselineAt: 200,
    latest: { a: 8 },
  };
  const now = 1000 + 30 * minute;
  const { record, news } = nextVisit(stored, [link("a", 9)], now);
  assert.deepEqual(record.baseline, { a: 5 });
  assert.equal(record.baselineAt, 200);
  assert.equal(record.at, now);
  assert.deepEqual(news, { since: 200, clicks: 4, top: { code: "a", clicks: 4 } });
});

test("past 30 minutes starts a new visit and reports news since then", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { a: 5 },
    baselineAt: 0,
    latest: { a: 8 },
  };
  const now = 1000 + 30 * minute + 1;
  const { record, news } = nextVisit(
    stored,
    [link("a", 11), link("b", 2)],
    now,
  );
  assert.deepEqual(record.baseline, { a: 8 });
  assert.equal(record.baselineAt, 1000);
  assert.equal(record.at, now);
  assert.deepEqual(record.latest, { a: 11, b: 2 });
  assert.deepEqual(news, {
    since: 1000,
    clicks: 5,
    top: { code: "a", clicks: 3 },
  });
});

test("deleted links do not count toward news and never go negative", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { gone: 20, a: 5 },
    baselineAt: 500,
    latest: { gone: 20, a: 5 },
  };
  const now = 1000 + 10 * minute;
  const { record, news } = nextVisit(stored, [link("a", 6)], now);
  assert.deepEqual(record.baseline, { gone: 20, a: 5 });
  assert.equal(record.baselineAt, 500);
  assert.deepEqual(news, { since: 500, clicks: 1, top: { code: "a", clicks: 1 } });
});

test("new links count all their clicks and unchanged links give no top", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { a: 5 },
    baselineAt: 500,
    latest: { a: 5 },
  };
  const now = 1000 + 10 * minute;
  const added = nextVisit(stored, [link("a", 5), link("b", 4)], now);
  assert.deepEqual(added.news, {
    since: 500,
    clicks: 4,
    top: { code: "b", clicks: 4 },
  });

  const unchanged = nextVisit(stored, [link("a", 5)], now);
  assert.deepEqual(unchanged.news, { since: 500, clicks: 0, top: null });
});

test("the top link is the one with the largest gain, and reloads keep news", () => {
  const stored: VisitRecord = {
    at: 1000,
    baseline: { a: 10, b: 10 },
    baselineAt: 500,
    latest: { a: 10, b: 10 },
  };
  const now = 1000 + 5 * minute;
  const { record, news } = nextVisit(
    stored,
    [link("a", 12), link("b", 15)],
    now,
  );
  assert.deepEqual(record.baseline, { a: 10, b: 10 });
  assert.equal(record.baselineAt, 500);
  assert.deepEqual(news, { since: 500, clicks: 7, top: { code: "b", clicks: 5 } });
});

test("clicks on a first link are news on the next visit", () => {
  const empty = nextVisit(null, [], 1000).record;
  const stored = withNewLink(empty, "a");
  const { news } = nextVisit(stored, [link("a", 5)], 1000 + 31 * minute);
  assert.deepEqual(news, {
    since: 1000,
    clicks: 5,
    top: { code: "a", clicks: 5 },
  });
});

test("aliases that match built-in names are counted like any other", () => {
  for (const code of ["constructor", "__proto__"]) {
    const start = nextVisit(null, [link("a", 1)], 1000).record;
    const fresh = nextVisit(
      start,
      [link("a", 1), link(code, 3)],
      1000 + 31 * minute,
    );
    assert.equal(fresh.news?.clicks, 3);
    const again = nextVisit(
      JSON.parse(JSON.stringify(fresh.record)),
      [link("a", 1), link(code, 4)],
      1000 + 70 * minute,
    );
    assert.equal(again.news?.clicks, 1);
  }
});
