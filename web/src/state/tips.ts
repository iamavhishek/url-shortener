import type { Link, Report, SampleLink, Tip } from "../types.ts";

const dayMs = 86400000;

const sum = (values: number[]) => values.reduce((acc, n) => acc + n, 0);

export function week(daily: number[]): { current: number; previous: number } {
  return {
    current: sum(daily.slice(-7)),
    previous: sum(daily.slice(-14, -7)),
  };
}

function top(rows: { name: string; count: number }[], skip: string[]) {
  let best: { name: string; count: number } | null = null;
  for (const row of rows) {
    if (skip.includes(row.name)) continue;
    if (best === null || row.count > best.count) best = row;
  }
  return best;
}

export function tips(
  report: Report,
  links: (Link | SampleLink)[],
  now: number,
): Tip[] {
  const result: Tip[] = [];

  if (report.daily.length >= 28) {
    const days = [0, 0, 0, 0, 0, 0, 0];
    const recent = report.daily.slice(-28);
    const start = Date.parse(report.start);
    const offset = report.daily.length - 28;
    if (Number.isFinite(start)) {
      for (const [i, clicks] of recent.entries()) {
        const date = new Date(start + (offset + i) * dayMs);
        days[date.getUTCDay()] += clicks;
      }
      const total = sum(recent);
      const max = Math.max(...days);
      const leaders = days.filter((count) => count === max).length;
      const active = days.filter((count) => count > 0).length;
      if (total >= 20 && active >= 2 && leaders === 1)
        result.push({
          kind: "weekday",
          day: days.indexOf(max),
          share: max / total,
        });
    }
  }

  if (report.total >= 10) {
    const referrer = top(report.breakdown.referrers ?? [], [""]);
    if (referrer && referrer.count / report.total >= 0.2)
      result.push({
        kind: "source",
        name: referrer.name,
        share: referrer.count / report.total,
      });
    const device = top(report.breakdown.devices ?? [], ["", "Unknown"]);
    if (device && device.count / report.total >= 0.5)
      result.push({
        kind: "device",
        name: device.name,
        share: device.count / report.total,
      });
  }

  const quiet = links
    .filter(
      (link) =>
        "created" in link &&
        typeof link.created === "string" &&
        Number.isFinite(Date.parse(link.created)) &&
        now - Date.parse(link.created) >= 14 * dayMs,
    )
    .filter((link) => link.daily.every((clicks) => clicks === 0))
    .map((link) => link.code);
  if (quiet.length) result.push({ kind: "quiet", codes: quiet });

  return result;
}
