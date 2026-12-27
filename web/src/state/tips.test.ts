import { test } from "node:test";
import assert from "node:assert/strict";
import { tips, week } from "./tips.ts";
import type { Link, Report, SampleLink } from "../types.ts";

const day = 86400000;
const now = Date.parse("2024-03-01T12:00:00.000Z");

const link = (code: string, clicks: number, daily: number[] = []): Link => ({
  code,
  url: "https://example.org/" + code,
  clicks,
  created: new Date(now - 30 * day).toISOString(),
  daily: daily.length ? daily : new Array(14).fill(0),
  blocked: false,
});

const sample = (code: string, daily: number[] = []): SampleLink => ({
  code,
  url: "https://example.org/" + code,
  title: "Sample",
  clicks: 0,
  sample: true,
  daily: daily.length ? daily : new Array(14).fill(0),
});

const report = (overrides: Partial<Report> = {}): Report => ({
  start: "2024-02-03T00:00:00.000Z",
  daily: new Array(28).fill(0),
  total: 0,
  previous: 0,
  breakdown: {},
  recent: [],
  ...overrides,
});

test("week sums the last 7 entries and the 7 before", () => {
  assert.deepEqual(week([]), { current: 0, previous: 0 });
  assert.deepEqual(week([1, 2, 3]), { current: 6, previous: 0 });
  const daily = Array.from({ length: 20 }, (_, i) => i + 1);
  assert.deepEqual(week(daily), { current: 119, previous: 70 });
});

test("tips come back in weekday, source, device, quiet order", () => {
  const daily = new Array(28).fill(0);
  daily[0] = 5; // Sunday
  daily[7] = 5;
  daily[14] = 5;
  daily[21] = 5;
  daily[1] = 1; // Monday
  const result = tips(
    report({
      start: "2024-01-07T00:00:00.000Z", // Sunday
      daily,
      total: 100,
      breakdown: {
        referrers: [{ name: "google.com", count: 30 }],
        devices: [{ name: "Mobile", count: 60 }],
      },
    }),
    [link("quiet-one", 0)],
    now,
  );
  assert.deepEqual(
    result.map((tip) => tip.kind),
    ["weekday", "source", "device", "quiet"],
  );
  assert.deepEqual(result[0], { kind: "weekday", day: 0, share: 20 / 21 });
  assert.deepEqual(result[1], { kind: "source", name: "google.com", share: 0.3 });
  assert.deepEqual(result[2], { kind: "device", name: "Mobile", share: 0.6 });
  assert.deepEqual(result[3], { kind: "quiet", codes: ["quiet-one"] });
});

test("weekday tip needs 28 entries, 20 clicks, 2 weekdays and no tie", () => {
  const start = "2024-01-07T00:00:00.000Z"; // Sunday
  const week = () => {
    const daily = new Array(28).fill(0);
    daily[0] = 10;
    daily[1] = 10;
    return daily;
  };

  // Fewer than 28 entries.
  assert.deepEqual(
    tips(report({ start, daily: week().slice(1), total: 100 }), [], now),
    [],
  );
  // At least 28 entries with exactly 20 clicks on two weekdays passes.
  const exactly20 = new Array(28).fill(0);
  exactly20[0] = 11;
  exactly20[1] = 9;
  const ok = tips(report({ start, daily: exactly20, total: 100 }), [], now);
  assert.deepEqual(ok, [{ kind: "weekday", day: 0, share: 11 / 20 }]);

  // Below 20 clicks.
  const low = week();
  low[0] = 9;
  low[1] = 10;
  assert.deepEqual(tips(report({ start, daily: low, total: 100 }), [], now), []);

  // Only one weekday has clicks.
  const oneDay = new Array(28).fill(0);
  oneDay[0] = 25;
  assert.deepEqual(
    tips(report({ start, daily: oneDay, total: 100 }), [], now),
    [],
  );

  // Tie for first place.
  const tie = new Array(28).fill(0);
  tie[0] = 15;
  tie[1] = 15;
  assert.deepEqual(tips(report({ start, daily: tie, total: 100 }), [], now), []);
});

test("weekday tip ignores entries before the last 28 and aligns from report.start", () => {
  const daily = new Array(35).fill(0);
  // Older week is pure noise.
  daily[0] = 500;
  // Last 28 start at index 7 (also Sunday).
  daily[7] = 20;
  daily[8] = 2;
  const result = tips(
    report({ start: "2024-01-07T00:00:00.000Z", daily, total: 500 }),
    [],
    now,
  );
  assert.deepEqual(result, [{ kind: "weekday", day: 0, share: 20 / 22 }]);
});

test("source tip requires total of 10 and a 0.2 share, skipping empty names", () => {
  assert.deepEqual(
    tips(
      report({
        total: 9,
        breakdown: { referrers: [{ name: "google.com", count: 9 }] },
      }),
      [],
      now,
    ),
    [],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: { referrers: [{ name: "google.com", count: 2 }] },
      }),
      [],
      now,
    ),
    [{ kind: "source", name: "google.com", share: 0.2 }],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: {
          referrers: [
            { name: "", count: 6 },
            { name: "google.com", count: 1 },
          ],
        },
      }),
      [],
      now,
    ),
    [],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: {
          referrers: [
            { name: "", count: 6 },
            { name: "google.com", count: 3 },
          ],
        },
      }),
      [],
      now,
    ),
    [{ kind: "source", name: "google.com", share: 0.3 }],
  );
});

test("device tip requires total of 10, a 0.5 share and a known device name", () => {
  assert.deepEqual(
    tips(
      report({
        total: 9,
        breakdown: { devices: [{ name: "Mobile", count: 9 }] },
      }),
      [],
      now,
    ),
    [],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: { devices: [{ name: "Mobile", count: 5 }] },
      }),
      [],
      now,
    ),
    [{ kind: "device", name: "Mobile", share: 0.5 }],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: { devices: [{ name: "Mobile", count: 4 }] },
      }),
      [],
      now,
    ),
    [],
  );
  // Unknown and empty names are skipped rather than treated as the top device.
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: {
          devices: [
            { name: "Unknown", count: 6 },
            { name: "", count: 1 },
            { name: "Mobile", count: 4 },
          ],
        },
      }),
      [],
      now,
    ),
    [],
  );
  assert.deepEqual(
    tips(
      report({
        total: 10,
        breakdown: {
          devices: [
            { name: "Unknown", count: 6 },
            { name: "Mobile", count: 5 },
          ],
        },
      }),
      [],
      now,
    ),
    [{ kind: "device", name: "Mobile", share: 0.5 }],
  );
});

test("quiet tip lists old zero-click links and ignores new, active and sample links", () => {
  const atBoundary: Link = {
    ...link("old", 0),
    created: new Date(now - 14 * day).toISOString(),
  };
  const tooNew: Link = {
    ...link("new", 0),
    created: new Date(now - 14 * day + 1).toISOString(),
  };
  const active: Link = {
    ...link("active", 4, [0, 0, 4]),
    created: new Date(now - 30 * day).toISOString(),
  };
  const result = tips(
    report(),
    [atBoundary, tooNew, active, sample("sample")],
    now,
  );
  assert.deepEqual(result, [{ kind: "quiet", codes: ["old"] }]);
  // No quiet links means no quiet tip at all.
  assert.deepEqual(tips(report(), [tooNew, active], now), []);
});
