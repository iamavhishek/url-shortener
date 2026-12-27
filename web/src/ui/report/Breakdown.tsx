import { useState } from "react";
import type { CSSProperties } from "react";
import { Monitor, Smartphone, Tablet } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import type { BreakdownKey, Report } from "../../types.ts";
import Button from "../kit/Button.tsx";
import { flagFor } from "./flags.ts";
import { number, percentage, titles, nameFor } from "./format.ts";

const devices: Partial<Record<string, LucideIcon>> = {
  Mobile: Smartphone,
  Desktop: Monitor,
  Tablet,
};

/** Said instead of an empty list, where an empty list is normal. */
const nothing: Partial<Record<BreakdownKey, string>> = {
  assistants: "No one has come from an AI chat in this period.",
  aiBots:
    "No visits from AI bots in this period. They are left out while bots are hidden.",
};

type BreakdownProps = {
  report: Report;
  options: BreakdownKey[];
};

export default function Breakdown({ report, options }: BreakdownProps) {
  const [key, setKey] = useState<BreakdownKey>(options[0]);
  const [all, setAll] = useState(false);
  const items = report.breakdown[key] ?? [];
  return (
    <section className="sheet split" aria-label={titles[key]}>
      <div className="box-head">
        {options.length === 1 ? (
          <h2>{titles[key]}</h2>
        ) : (
          <div className="tabs">
            {options.map((option) => (
              <button
                key={option}
                aria-pressed={option === key}
                onClick={() => setKey(option)}
              >
                {titles[option]}
              </button>
            ))}
          </div>
        )}
        <p>Clicks</p>
      </div>
      {!items.length && nothing[key] && <p className="blank">{nothing[key]}</p>}
      <div className="ranks">
        {items.slice(0, all ? items.length : 5).map(({ name, count }) => {
          const text = nameFor(key, name);
          const Icon = key === "devices" ? devices[name] : undefined;
          const flag = key === "countries" ? flagFor(name) : "";
          return (
            <div key={name} className="rank-row">
              <span
                className="rank-fill"
                style={{ "--share": count / report.total } as CSSProperties}
              />
              {Icon && <Icon aria-hidden="true" />}
              {flag && (
                <span className="flag" aria-hidden="true">
                  {flag}
                </span>
              )}
              <span className="rank-name" title={text}>
                {text}
              </span>
              <b>{number(count)}</b>
              <small>{percentage(count, report.total)}</small>
            </div>
          );
        })}
      </div>
      {items.length > 5 && (
        <Button variant="ghost" className="more" onClick={() => setAll(!all)}>
          {all ? "Show fewer" : `Show all ${items.length}`}
        </Button>
      )}
      {key === "assistants" && items.length > 0 && (
        <p className="footnote">
          People who followed your links from an assistant’s answer.
        </p>
      )}
      {key === "aiBots" && items.length > 0 && (
        <p className="footnote">
          The assistants’ own bots, reading your pages to answer or learn.
        </p>
      )}
      {key === "countries" && (
        <p className="footnote">
          Approximate ·{" "}
          <a href="https://www.iplocate.io" target="_blank" rel="noreferrer">
            IP address data by IPLocate.io
          </a>
        </p>
      )}
    </section>
  );
}
