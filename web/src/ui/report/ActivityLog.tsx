import { day } from "./format.ts";
import type { Report } from "../../types.ts";

type ActivityLogProps = {
  report: Report;
  inspect: (code: string) => void;
};

export default function ActivityLog({ report, inspect }: ActivityLogProps) {
  return (
    <section className="sheet activity">
      <div className="box-head">
        <h2>Recent clicks</h2>
        <p>Latest 25 · UTC</p>
      </div>
      <div className="table-head activity-head">
        <span>Time and link</span>
        <span>Source</span>
        <span>Device</span>
        <span>Location</span>
      </div>
      {!report.recent.length && (
        <p className="blank">No clicks in this period</p>
      )}
      {report.recent.map((v, i) => (
        <article key={i}>
          <div>
            <button onClick={() => inspect(v.code)}>/s/{v.code}</button>
            <p>
              {day(new Date(v.time))} ·{" "}
              {new Date(v.time).toISOString().slice(11, 19)}
            </p>
          </div>
          <div>
            <b>{v.referrer || "Direct or unknown"}</b>
            <p>
              {[v.source, v.campaign].filter(Boolean).join(" · ") || "Untagged"}
            </p>
          </div>
          <div>
            <b>
              {v.device}
              {v.automated ? " · Likely bot" : ""}
            </b>
            <p>
              {v.browser} · {v.os}
            </p>
          </div>
          <div>
            <b>{v.country || "Unknown location"}</b>
            <p>{[v.city, v.region].filter(Boolean).join(", ")}</p>
          </div>
        </article>
      ))}
      <p className="footnote">
        Approximate locations ·{" "}
        <a href="https://db-ip.com" target="_blank" rel="noreferrer">
          IP Geolocation by DB-IP
        </a>
      </p>
    </section>
  );
}
