import { test } from "node:test";
import assert from "node:assert/strict";
import { sampleReport, demoLinks } from "./sampleRepo.ts";

test("sample reports reconcile across links, dates and breakdowns", () => {
  for (const days of [7, 30, 90]) {
    for (const exclude of [true, false]) {
      const report = sampleReport("", days, exclude);
      const sum = (items: number[]) =>
        items.reduce((acc, n) => acc + n, 0);
      assert.equal(report.daily.length, days);
      assert.equal(sum(report.daily), report.total);
      assert.equal(
        sum(
          demoLinks.map((item) => sampleReport(item.code, days, exclude).total),
        ),
        report.total,
      );
      for (const rows of Object.values(report.breakdown))
        assert.equal(sum(rows.map((row) => row.count)), report.total);
    }
  }
});
