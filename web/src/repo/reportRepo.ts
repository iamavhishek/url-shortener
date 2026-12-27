import { request } from "./http.ts";
import type { LinkReport } from "../types.ts";

export function sendReport(report: LinkReport): Promise<void> {
  return request<void>("reports", "POST", report);
}
