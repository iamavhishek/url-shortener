import type { BreakdownKey } from "../../types.ts";

export const number = (n: number): string => n.toLocaleString();
export const date = (start: string, i: number): Date =>
  new Date(Date.parse(start) + i * 86400000);
export const day = (d: Date): string =>
  d.toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    timeZone: "UTC",
  });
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
};
export function nameFor(key: BreakdownKey, value: string): string {
  if (value) return key === "links" ? "/s/" + value : value;
  if (key === "referrers") return "Direct or unknown";
  if (key === "campaigns" || key === "sources") return "Untagged";
  return "Unknown";
}
