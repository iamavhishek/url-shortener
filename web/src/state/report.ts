import { useEffect, useState } from "react";
import { withSession } from "./session.ts";
import { fetchReport } from "../repo/analyticsRepo.ts";
import { sampleReport } from "../repo/sampleRepo.ts";
import { errorMessage } from "./errors.ts";
import type { Days, Link, Report, SampleLink } from "../types.ts";

export { demoLinks } from "../repo/sampleRepo.ts";

type ReportOptions = {
  demo: boolean;
  enabled: boolean;
  code: string;
  days: Days;
  exclude: boolean;
  links: (Link | SampleLink)[];
  tab: string;
};

export function useReport({
  demo,
  enabled,
  code,
  days,
  exclude,
  links,
  tab,
}: ReportOptions): { report: Report | null; days: Days; issue: string } {
  const [loaded, setLoaded] = useState<{
    code: string;
    days: Days;
    report: Report;
  }>();
  const [issue, setIssue] = useState("");
  useEffect(() => {
    if (demo || !enabled) return;
    let current = true;
    setIssue("");
    withSession((token) =>
      fetchReport({ code, days, excludeBots: exclude }, token),
    )
      .then((data) => {
        if (current) setLoaded({ code, days, report: data });
      })
      .catch((err: unknown) => {
        if (current) setIssue(errorMessage(err));
      });
    return () => {
      current = false;
    };
  }, [code, days, exclude, links, enabled, tab, demo]);
  if (demo && enabled)
    return { report: sampleReport(code, days, exclude), days, issue: "" };
  // The last report of the same link stays up while a new range loads.
  // Its own range comes along, so labels always match the numbers.
  return {
    days: loaded?.days ?? days,
    report: enabled && loaded?.code === code ? loaded.report : null,
    issue,
  };
}
