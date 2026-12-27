import { test } from "node:test";
import assert from "node:assert/strict";
import { curve } from "./curve.ts";

test("the curve passes every point and stays within neighbouring values", () => {
  const values = [0, 0, 8, 3, 3, 40, 1];
  const path = curve(values.map((y, x) => [x, y]));
  const parts = path.split("C").slice(1);
  assert.equal(parts.length, values.length - 1);
  parts.forEach((part, i) => {
    const [, y1, , y2, x, y] = part.trim().split(" ").map(Number);
    assert.deepEqual([x, y], [i + 1, values[i + 1]]);
    const low = Math.min(values[i], values[i + 1]) - 1e-9;
    const high = Math.max(values[i], values[i + 1]) + 1e-9;
    assert.ok(y1 >= low && y1 <= high && y2 >= low && y2 <= high, part);
  });
});
