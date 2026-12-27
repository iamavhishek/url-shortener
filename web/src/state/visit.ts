import type { Link, News, VisitRecord } from "../types.ts";

const visitWindow = 30 * 60 * 1000;

export function nextVisit(
  stored: VisitRecord | null,
  links: Link[],
  now: number,
): { record: VisitRecord; news: News | null } {
  // An alias can match a built-in name such as "constructor", so only own keys count.
  const latest: Record<string, number> = Object.fromEntries(
    links.map((link) => [link.code, link.clicks]),
  );

  const codes = Object.keys(latest);
  const first =
    stored === null ||
    (codes.length > 0 && !codes.some((code) => Object.hasOwn(stored.latest, code)));

  let baseline: Record<string, number>;
  let baselineAt: number;
  if (first) {
    // baselineAt stays 0 until a new visit begins, so news is hidden.
    baseline = latest;
    baselineAt = 0;
  } else if (now - stored.at > visitWindow) {
    baseline = stored.latest;
    baselineAt = stored.at;
  } else {
    baseline = stored.baseline;
    baselineAt = stored.baselineAt;
  }

  const record: VisitRecord = { at: now, baseline, baselineAt, latest };
  if (baselineAt === 0) return { record, news: null };

  let clicks = 0;
  let top: { code: string; clicks: number } | null = null;
  for (const link of links) {
    const seen = Object.hasOwn(baseline, link.code) ? baseline[link.code] : 0;
    const gain = Math.max(0, link.clicks - seen);
    clicks += gain;
    if (gain > 0 && (top === null || gain > top.clicks))
      top = { code: link.code, clicks: gain };
  }
  return { record, news: { since: baselineAt, clicks, top } };
}

/** Remembers a new link, so its first clicks count as news on the next visit. */
export function withNewLink(stored: VisitRecord, code: string): VisitRecord {
  return {
    ...stored,
    latest: Object.fromEntries([...Object.entries(stored.latest), [code, 0]]),
  };
}
