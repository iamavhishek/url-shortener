import { useState } from "react";
import { Activity } from "lucide-react";
import Empty from "../Empty.tsx";
import { flagFor } from "./flags.ts";
import { ago, day } from "./format.ts";
import type { Report } from "../../types.ts";

type ActivityLogProps = {
  report: Report;
  /** Likely bots are left out. */
  exclude: boolean;
  inspect: (code: string) => void;
};

export default function ActivityLog({
  report,
  exclude,
  inspect,
}: ActivityLogProps) {
  const [now] = useState(Date.now);
  if (!report.recent.length)
    return (
      <Empty
        icon={Activity}
        title="No clicks in the last 90 days"
        text={
          exclude
            ? "Likely bots are hidden. Turn off Hide bots to see every click."
            : "New clicks are listed here as soon as someone opens a link."
        }
        ghost="rows"
      />
    );
  return (
    <section className="sheet activity" aria-label="Recent clicks">
      <div className="table-head activity-table">
        <span>Link</span>
        <span>Source</span>
        <span>Device</span>
        <span>Location</span>
        <span className="num">Time</span>
      </div>
      {report.recent.map((v, i) => {
        const time = new Date(v.time);
        const place = [v.city, v.region].filter(Boolean).join(", ");
        return (
          <article key={i} className="table-row activity-table">
            <div>
              <button onClick={() => inspect(v.code)}>/s/{v.code}</button>
            </div>
            <div>
              <b>{v.referrer || "Direct or unknown"}</b>
              <p>{[v.source, v.campaign].filter(Boolean).join(" · ")}</p>
            </div>
            <div>
              <b>
                {v.device}
                {v.automated ? ` · ${v.ai ? v.ai + " bot" : "Likely bot"}` : ""}
              </b>
              <p>
                {v.browser} · {v.os}
              </p>
            </div>
            <div>
              <b>
                {flagFor(v.country) && (
                  <span className="flag" aria-hidden="true">
                    {flagFor(v.country)}
                  </span>
                )}
                {v.country || "Unknown location"}
              </b>
              {place && <p>{place}</p>}
            </div>
            <time
              dateTime={v.time}
              title={`${day(time)}, ${time.toISOString().slice(11, 19)} UTC`}
            >
              {ago(time.getTime(), now)}
            </time>
          </article>
        );
      })}
      <p className="footnote">
        The latest 25 clicks from the last 90 days. Locations are approximate ·{" "}
        <a href="https://www.iplocate.io" target="_blank" rel="noreferrer">
          IP address data by IPLocate.io
        </a>
      </p>
    </section>
  );
}
