import type { VisitRecord } from "../types.ts";

const key = "snip-visit";

function isCounts(value: unknown): value is Record<string, number> {
  if (typeof value !== "object" || value === null || Array.isArray(value))
    return false;
  return Object.values(value).every(
    (count) => typeof count === "number" && Number.isFinite(count),
  );
}

function isRecord(value: unknown): value is VisitRecord {
  if (typeof value !== "object" || value === null) return false;
  const r = value as Record<string, unknown>;
  return (
    typeof r["at"] === "number" &&
    Number.isFinite(r["at"]) &&
    typeof r["baselineAt"] === "number" &&
    Number.isFinite(r["baselineAt"]) &&
    isCounts(r["baseline"]) &&
    isCounts(r["latest"])
  );
}

export function readVisit(): VisitRecord | null {
  try {
    const raw = globalThis.localStorage?.getItem(key);
    if (!raw) return null;
    const parsed: unknown = JSON.parse(raw);
    return isRecord(parsed) ? parsed : null;
  } catch {
    return null;
  }
}

export function saveVisit(record: VisitRecord): void {
  try {
    const value: VisitRecord = {
      at: record.at,
      baseline: record.baseline,
      baselineAt: record.baselineAt,
      latest: record.latest,
    };
    globalThis.localStorage?.setItem(key, JSON.stringify(value));
  } catch {
    // Storage may be missing or blocked; visit tracking is best effort.
  }
}
