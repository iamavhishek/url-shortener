import { test } from "node:test";
import assert from "node:assert/strict";
import { readVisit, saveVisit } from "./visitRepo.ts";
import type { VisitRecord } from "../types.ts";

const key = "snip-visit";
const record: VisitRecord = {
  at: 1000,
  baseline: { a: 2 },
  baselineAt: 0,
  latest: { a: 5 },
};

function withStorage(storage: unknown, run: () => void) {
  const descriptor = Object.getOwnPropertyDescriptor(globalThis, "localStorage");
  Object.defineProperty(globalThis, "localStorage", {
    value: storage,
    configurable: true,
    writable: true,
  });
  try {
    run();
  } finally {
    if (descriptor) Object.defineProperty(globalThis, "localStorage", descriptor);
    else delete (globalThis as { localStorage?: unknown }).localStorage;
  }
}

test("visit storage works without localStorage", () => {
  assert.equal(readVisit(), null);
  assert.doesNotThrow(() => saveVisit(record));
});

test("visit storage round-trips and never includes an email address", () => {
  const data = new Map<string, string>();
  const storage = {
    getItem: (name: string) => data.get(name) ?? null,
    setItem: (name: string, value: string) => void data.set(name, value),
  };
  withStorage(storage, () => {
    saveVisit({ ...record, email: "alice@example.org" } as VisitRecord);
    assert.equal(readVisit()?.at, 1000);
    assert.deepEqual(readVisit()?.latest, { a: 5 });
    const raw = data.get(key) ?? "";
    assert.ok(!raw.includes("alice@example.org"));
    assert.ok(!raw.includes("email"));
  });
});

test("visit storage ignores bad JSON and wrong shapes", () => {
  for (const raw of [
    "{not json",
    "null",
    "[]",
    JSON.stringify({ at: 1, baseline: {}, baselineAt: 0 }),
    JSON.stringify({ at: 1, baseline: { a: "2" }, baselineAt: 0, latest: {} }),
    JSON.stringify({ at: 1, baseline: [], baselineAt: 0, latest: {} }),
    JSON.stringify({ at: "1", baseline: {}, baselineAt: 0, latest: {} }),
  ]) {
    withStorage({ getItem: () => raw, setItem: () => {} }, () => {
      assert.equal(readVisit(), null, raw);
    });
  }
});

test("blocked storage never throws", () => {
  const blocked = {
    getItem: () => {
      throw new Error("blocked");
    },
    setItem: () => {
      throw new Error("blocked");
    },
  };
  withStorage(blocked, () => {
    assert.equal(readVisit(), null);
    assert.doesNotThrow(() => saveVisit(record));
  });
});
