import { useState } from "react";
import type { Days, Link, Report, SampleLink } from "../../types.ts";
import Button from "../kit/Button.tsx";
import Spark from "../dash/Spark.tsx";
import ShareButtons from "../ShareButtons.tsx";
import SiteIcon from "../SiteIcon.tsx";
import { number, percentage, period } from "./format.ts";

type TopLinksProps = {
  report: Report;
  days: Days;
  links: (Link | SampleLink)[];
  inspect: (code: string) => void;
  openLinks: () => void;
};

export default function TopLinks({
  report,
  days,
  links,
  inspect,
  openLinks,
}: TopLinksProps) {
  const [error, setError] = useState("");
  const top = (report.breakdown.links ?? [])
    .flatMap(({ name, count }) => {
      const link = links.find((item) => item.code === name);
      return link ? [{ link, count }] : [];
    })
    .slice(0, 5);
  return (
    <section className="sheet top-links">
      <div className="box-head">
        <h2>Top links</h2>
        <Button variant="ghost" onClick={openLinks}>
          See all {links.length}
        </Button>
      </div>
      <ul>
        {top.map(({ link, count }) => (
          <li key={link.code}>
            <SiteIcon url={link.url} sample={"sample" in link} />
            <div className="top-name">
              <button
                title="View analytics"
                onClick={() => inspect(link.code)}
              >
                /s/{link.code}
              </button>
              <p title={link.url}>{link.url.replace(/^https?:\/\//, "")}</p>
            </div>
            <Spark values={link.daily} />
            <p className="top-count">
              <b>{number(count)}</b>
              <small>{percentage(count, report.total)}</small>
            </p>
            {!("sample" in link) && (
              <div className="top-share">
                <ShareButtons code={link.code} onError={setError} compact />
              </div>
            )}
          </li>
        ))}
      </ul>
      {error && <p role="alert">{error}</p>}
      {top.length > 0 && (
        <p className="footnote">
          Clicks {period(days)}. The small charts show the last 14 days.
        </p>
      )}
    </section>
  );
}
