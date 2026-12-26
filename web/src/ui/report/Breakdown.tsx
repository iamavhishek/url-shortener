import { useState } from "react";
import type { CSSProperties } from "react";
import { ArrowUpRight } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import type { BreakdownKey, Report } from "../../types.ts";
import { number, percentage, titles, nameFor } from "./format.ts";

const flags: Partial<Record<string, string>> = {
  "United States": "🇺🇸",
  "United Kingdom": "🇬🇧",
  India: "🇮🇳",
  Germany: "🇩🇪",
  Canada: "🇨🇦",
  Nepal: "🇳🇵",
  Australia: "🇦🇺",
  France: "🇫🇷",
};

const headings: Partial<Record<BreakdownKey, string>> = {
  referrers: "Traffic sources",
  countries: "Locations",
  browsers: "Software",
};

type BreakdownProps = {
  report: Report;
  options: BreakdownKey[];
  icon: LucideIcon;
  inspect?: (code: string) => void;
};

export default function Breakdown({
  report,
  options,
  icon: Icon,
  inspect,
}: BreakdownProps) {
  const [key, setKey] = useState<BreakdownKey>(options[0]);
  const items = report.breakdown[key] || [];
  return (
    <section className="sheet split">
      <div className="box-head">
        <h2>
          <Icon />
          {headings[options[0]] || titles[key]}
        </h2>
        {options.length > 1 && (
          <select
            aria-label={titles[options[0]] + " breakdown"}
            value={key}
            onChange={(e) =>
              setKey(options.find((o) => o === e.target.value) ?? key)
            }
          >
            {options.map((o) => (
              <option key={o} value={o}>
                {titles[o]}
              </option>
            ))}
          </select>
        )}
      </div>
      {!items.length && <p className="blank">No clicks in this period</p>}
      {items.map(({ name, count }) => {
        const text = nameFor(key, name);
        return (
          <div key={name} className="rank-row">
            <div className="rank-line">
              {key === "countries" && flags[name] && (
                <span className="flag" aria-hidden="true">
                  {flags[name]}
                </span>
              )}
              {key === "links" ? (
                <button
                  className="rank-name"
                  onClick={() => inspect?.(name)}
                >
                  <span className="rank-text">{text}</span>
                  <ArrowUpRight />
                </button>
              ) : (
                <span className="rank-name" title={text}>
                  {text}
                </span>
              )}
              <b>{number(count)}</b>
              <small>{percentage(count, report.total)}</small>
            </div>
            <div className="rank-track">
              <div
                className="rank-fill"
                style={
                  { "--share": (100 * count) / report.total + "%" } as CSSProperties
                }
              />
            </div>
          </div>
        );
      })}
      {options.includes("countries") && (
        <p className="footnote">
          Approximate ·{" "}
          <a href="https://db-ip.com" target="_blank" rel="noreferrer">
            IP Geolocation by DB-IP
          </a>
        </p>
      )}
    </section>
  );
}
