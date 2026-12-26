import { date, titles, nameFor } from "./format.ts";
import type { BreakdownKey, Report } from "../../types.ts";

function isBreakdownKey(value: string): value is BreakdownKey {
  return value in titles;
}

export function exportCsv(report: Report) {
  const rows: (string | number)[][] = [
    [report.sample ? "Sample metric" : "Metric", "Label", "Clicks"],
  ];
  report.daily.forEach((n, i) =>
    rows.push(["UTC day", date(report.start, i).toISOString().slice(0, 10), n]),
  );
  for (const [key, items] of Object.entries(report.breakdown)) {
    if (!items || !isBreakdownKey(key)) continue;
    for (const item of items)
      rows.push([titles[key], nameFor(key, item.name), item.count]);
  }
  function cell(v: string | number) {
    let s = String(v);
    if (/^\s*[=+@-]/.test(s)) s = "'" + s;
    return '"' + s.replaceAll('"', '""') + '"';
  }
  const csv = rows.map((row) => row.map(cell).join(",")).join("\r\n");
  const link = document.createElement("a");
  link.href = URL.createObjectURL(
    new Blob([csv], { type: "text/csv;charset=utf-8" }),
  );
  link.download =
    (report.sample ? "snip-sample-" : "snip-") +
    report.start.slice(0, 10) +
    ".csv";
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 1000);
}
