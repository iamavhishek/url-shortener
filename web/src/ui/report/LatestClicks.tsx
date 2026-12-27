import { useState } from "react";
import { Globe2 } from "lucide-react";
import type { Report } from "../../types.ts";
import Button from "../kit/Button.tsx";
import { flagFor } from "./flags.ts";
import { ago, nameFor } from "./format.ts";

type LatestClicksProps = {
  report: Report;
  /** All clicks belong to one link, so its name isn't repeated. */
  single: boolean;
  inspect: (code: string) => void;
  openActivity: () => void;
};

export default function LatestClicks({
  report,
  single,
  inspect,
  openActivity,
}: LatestClicksProps) {
  const [now] = useState(Date.now);
  return (
    <section className="sheet latest">
      <div className="box-head">
        <h2>Latest clicks</h2>
        <Button variant="ghost" onClick={openActivity}>
          See all
        </Button>
      </div>
      <ul>
        {report.recent.slice(0, 5).map((visit, i) => {
          const source =
            visit.automated && visit.ai
              ? visit.ai + " bot"
              : nameFor("referrers", visit.referrer);
          const place = [visit.city, visit.country];
          return (
            <li key={i}>
              <span className="place" aria-hidden="true">
                {flagFor(visit.country) || <Globe2 />}
              </span>
              {single ? (
                <b>{source}</b>
              ) : (
                <button onClick={() => inspect(visit.code)}>
                  /s/{visit.code}
                </button>
              )}
              <time dateTime={visit.time}>
                {ago(Date.parse(visit.time), now)}
              </time>
              <p>
                {[single ? visit.device : source, ...place]
                  .filter(Boolean)
                  .join(" · ")}
              </p>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
