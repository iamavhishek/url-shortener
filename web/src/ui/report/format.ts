import type { BreakdownKey, Days } from "../../types.ts";

export const number = (n: number): string => n.toLocaleString();
export const date = (start: string, i: number): Date =>
  new Date(Date.parse(start) + i * 86400000);
export const day = (d: Date): string =>
  d.toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    timeZone: "UTC",
  });
/** Completes "clicks …". */
export const period = (days: Days): string =>
  days === "all" ? "since the first one" : `in the last ${days} days`;
export const percentage = (n: number, total: number): string =>
  total ? Math.round((n / total) * 100) + "%" : "0%";
export const titles: Record<BreakdownKey, string> = {
  links: "Top links",
  referrers: "Referrers",
  sources: "UTM sources",
  campaigns: "Campaigns",
  devices: "Devices",
  systems: "OS",
  browsers: "Browsers",
  countries: "Countries",
  regions: "Regions",
  cities: "Cities",
  traffic: "Traffic",
  assistants: "From AI chats",
  aiBots: "AI bots",
};
export function nameFor(key: BreakdownKey, value: string): string {
  if (value) return key === "links" ? "/s/" + value : value;
  if (key === "referrers") return "Direct or unknown";
  if (key === "campaigns" || key === "sources") return "Untagged";
  return "Unknown";
}

const relative = new Intl.RelativeTimeFormat("en", { numeric: "auto" });
export function ago(then: number, now: number): string {
  const minutes = Math.floor((now - then) / 60000);
  if (minutes < 1) return "just now";
  if (minutes < 60) return relative.format(-minutes, "minute");
  if (minutes < 1440) return relative.format(-Math.floor(minutes / 60), "hour");
  return relative.format(-Math.floor(minutes / 1440), "day");
}
