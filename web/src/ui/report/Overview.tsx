import type { ReactNode } from "react";
import { ArrowUpRight, Globe2, Monitor, Link2 } from "lucide-react";
import { number, date, day } from "./format.ts";
import Trend from "./Trend.tsx";
import Devices from "./Devices.tsx";
import Breakdown from "./Breakdown.tsx";
import type { Report } from "../../types.ts";

type OverviewProps = {
  report: Report;
  inspect: (code: string) => void;
};

export default function Overview({ report, inspect }: OverviewProps) {
  const { daily, breakdown } = report;
  const peak = Math.max(...daily);
  const bot =
    breakdown.traffic?.find((item) => item.name === "Likely bot")?.count || 0;
  const delta = report.previous
    ? (Number(((report.total / report.previous - 1) * 100).toFixed(1)) || 0).toFixed(1)
    : null;
  const stats: [string, string, ReactNode][] = [
    [
      "Total clicks",
      number(report.total),
      delta !== null ? (
        <>
          <strong
            className={
              "change " + (Number(delta) < 0 ? "negative" : "positive")
            }
          >
            {Number(delta) >= 0 ? "+" : ""}
            {delta}%
          </strong>{" "}
          vs prior period
        </>
      ) : (
        "No prior traffic"
      ),
    ],
    [
      "Clicks today",
      number(daily[daily.length - 1]),
      number(daily[daily.length - 2]) + " yesterday",
    ],
    [
      "Peak clicks",
      number(peak),
      peak
        ? day(date(report.start, daily.indexOf(peak))) + " · Best day"
        : "No traffic yet",
    ],
    [
      "Daily average",
      number(Math.round(report.total / daily.length)),
      "Over " + daily.length + " days",
    ],
  ];
  return (
    <>
      <div className="metrics">
        {stats.map(([title, value, detail], i) => (
          <div className="metric" key={title}>
            <div className="metric-label">{title}</div>
            <b className={"metric-value" + (i === 0 ? " headline-count" : "")}>
              {value}
            </b>
            <p className="metric-detail">{detail}</p>
          </div>
        ))}
      </div>
      <div className="overview-grid">
        <Trend key={report.start} report={report} />
        <div className="side-stack">
          <Devices report={report} />
          <Breakdown
            report={report}
            options={["browsers", "systems"]}
            icon={Monitor}
          />
        </div>
      </div>
      <div className="split-grid">
        <Breakdown
          report={report}
          options={["links"]}
          icon={Link2}
          inspect={inspect}
        />
        <Breakdown
          report={report}
          options={["referrers", "sources", "campaigns"]}
          icon={ArrowUpRight}
        />
        <Breakdown
          report={report}
          options={["countries", "regions", "cities"]}
          icon={Globe2}
        />
      </div>
      <details className="about">
        <summary>About this data</summary>
        <p>
          {number(bot)} likely bot clicks in this report. Earlier clicks from
          before tracking are included only in lifetime totals. UTC dates · Up
          to 10 results per breakdown. Clicks count redirects, including repeat
          visits. Missing referrers appear as direct or unknown. Device and bot
          detection are estimates.
        </p>
      </details>
    </>
  );
}
