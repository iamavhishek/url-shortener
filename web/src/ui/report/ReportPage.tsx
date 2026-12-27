import { useState } from "react";
import { tips } from "../../state/tips.ts";
import type { Days, Link, Report, SampleLink } from "../../types.ts";
import Breakdown from "./Breakdown.tsx";
import ClicksPanel from "./ClicksPanel.tsx";
import LatestClicks from "./LatestClicks.tsx";
import Tips from "./Tips.tsx";
import TopLinks from "./TopLinks.tsx";
import type { RangeProps } from "./HideBots.tsx";
import { number } from "./format.ts";

type ReportPageProps = RangeProps & {
  /** The range the report covers; `range` may already ask for the next one. */
  days: Days;
  report: Report;
  links: (Link | SampleLink)[];
  /** Set when the report is about this link alone. */
  link?: Link | SampleLink;
  inspect: (code: string) => void;
  openLinks: () => void;
  openActivity: () => void;
};

/** Analytics for every link together (Home) or for one link. */
export default function ReportPage({
  report,
  days,
  range,
  setRange,
  links,
  link,
  inspect,
  openLinks,
  openActivity,
}: ReportPageProps) {
  const [now] = useState(Date.now);
  const lifetime = link
    ? link.clicks
    : links.reduce((sum, item) => sum + item.clicks, 0);
  const bots =
    report.breakdown.traffic?.find((item) => item.name === "Likely bot")
      ?.count ?? 0;
  const clicks = (
    <ClicksPanel
      report={report}
      days={days}
      lifetime={lifetime}
      range={range}
      setRange={setRange}
    />
  );
  // One message says it all; the lists would only repeat it.
  if (!report.total) return clicks;
  const referrers = (
    <Breakdown
      report={report}
      options={["referrers", "sources", "campaigns"]}
    />
  );
  return (
    <>
      <div className="home-grid">
        {clicks}
        {link ? (
          referrers
        ) : (
          <TopLinks
            report={report}
            days={days}
            links={links}
            inspect={inspect}
            openLinks={openLinks}
          />
        )}
        <LatestClicks
          report={report}
          single={!!link}
          inspect={inspect}
          openActivity={openActivity}
        />
        <Tips
          tips={tips(report, link ? [] : links, now)}
          days={days}
          total={report.total}
        />
      </div>
      <div className="report-grid">
        {!link && referrers}
        <Breakdown report={report} options={["countries"]} />
        <Breakdown
          report={report}
          options={["devices", "browsers", "systems"]}
        />
        <Breakdown report={report} options={["assistants", "aiBots"]} />
      </div>
      <details className="about">
        <summary>About this data</summary>
        <p>
          {number(bots)} likely bot clicks in this report. Clicks from before
          tracking began count toward each link’s total, not in this report.
          Days are in UTC, and each list holds up to 10 results. Clicks count
          redirects, including repeat visits. AI chats that hide where a click
          came from can’t be counted as such. Missing referrers appear as direct or unknown. Device and bot
          detection are estimates.
        </p>
      </details>
    </>
  );
}
