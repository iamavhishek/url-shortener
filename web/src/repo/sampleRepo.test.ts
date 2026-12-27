import { test } from "node:test";
import assert from "node:assert/strict";
import { sampleReport, demoLinks } from "./sampleRepo.ts";

test("sample reports reconcile across links, dates and breakdowns", () => {
  for (const days of [7, 30, 90, "all"] as const) {
    for (const exclude of [true, false]) {
      const report = sampleReport("", days, exclude);
      const sum = (items: number[]) =>
        items.reduce((acc, n) => acc + n, 0);
      assert.equal(report.daily.length, days === "all" ? 180 : days);
      assert.equal(sum(report.daily), report.total);
      assert.equal(
        sum(
          demoLinks.map((item) => sampleReport(item.code, days, exclude).total),
        ),
        report.total,
      );
      const { assistants = [], aiBots = [], ...rest } = report.breakdown;
      assert.ok(assistants.length > 0);
      assert.equal(aiBots.length > 0, !exclude);
      for (const rows of Object.values(rest))
        assert.equal(sum(rows.map((row) => row.count)), report.total);
    }
  }
});
