import { request } from "./http.ts";
import type { Report, ReportQuery } from "../types.ts";

export function fetchReport(
  { code, days, excludeBots }: ReportQuery,
  token: string | null,
): Promise<Report> {
  const query = new URLSearchParams({
    code,
    days: String(days),
    excludeBots: String(excludeBots),
  });
  return request<Report>("analytics?" + query, "GET", undefined, token);
}
