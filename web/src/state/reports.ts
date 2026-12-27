import { sendReport } from "../repo/reportRepo.ts";
import type { LinkReport } from "../types.ts";

export function reportLink(report: LinkReport): Promise<void> {
  return sendReport(report);
}
