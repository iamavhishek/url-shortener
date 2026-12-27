import { CalendarHeart, Compass, MonitorSmartphone, MoonStar } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import type { Days, Tip } from "../../types.ts";
import { period } from "./format.ts";

const weekdays = [
  "Sunday",
  "Monday",
  "Tuesday",
  "Wednesday",
  "Thursday",
  "Friday",
  "Saturday",
];
const devices: Partial<Record<string, string>> = {
  Mobile: "Most people click on a phone",
  Desktop: "Most people click on a computer",
  Tablet: "Most people click on a tablet",
};
const share = (n: number) => Math.round(n * 100) + "%";

function wording(tip: Tip, range: string): [LucideIcon, string, string] {
  switch (tip.kind) {
    case "weekday":
      return [
        CalendarHeart,
        `${weekdays[tip.day]} is your best day`,
        `It brought ${share(tip.share)} of your clicks in the last four weeks. Try sharing then.`,
      ];
    case "source":
      return [
        Compass,
        `${tip.name} sends you the most clicks`,
        `It brought ${share(tip.share)} of them ${range}.`,
      ];
    case "device":
      return [
        MonitorSmartphone,
        devices[tip.name] ?? `Most clicks come from ${tip.name}`,
        `That’s ${share(tip.share)} of clicks ${range}. Check that your pages work well there.`,
      ];
    case "quiet": {
      const one = tip.codes.length === 1;
      const names = tip.codes.slice(0, 2).map((code) => "/s/" + code);
      const rest = tip.codes.length - names.length;
      if (rest) names.push(`${rest} more`);
      return [
        MoonStar,
        one ? "One link has gone quiet" : `${tip.codes.length} links have gone quiet`,
        `No clicks in two weeks on ${new Intl.ListFormat("en").format(names)}. Share ${one ? "it" : "them"} again.`,
      ];
    }
  }
}

type TipsProps = {
  tips: Tip[];
  days: Days;
  /** Clicks in the report. */
  total: number;
};

/** Sources and devices are compared from this many clicks on. */
const enough = 10;

export default function Tips({ tips, days, total }: TipsProps) {
  return (
    <section className="sheet tips">
      <div className="box-head">
        <h2>Insights</h2>
      </div>
      {tips.length ? (
        <ul>
          {tips.map((tip) => {
            const [Icon, title, text] = wording(tip, period(days));
            return (
              <li key={tip.kind}>
                <Icon aria-hidden="true" />
                <div>
                  <h3>{title}</h3>
                  <p>{text}</p>
                </div>
              </li>
            );
          })}
        </ul>
      ) : (
        <div className="tips-empty">
          <h3>
            {total < enough
              ? `${enough - total} more ${enough - total === 1 ? "click" : "clicks"} to your first insight`
              : "Nothing stands out yet"}
          </h3>
          {total < enough && (
            <progress value={total} max={enough} aria-label="Clicks so far" />
          )}
          <p>
            You’ll see your best day, your top source and what people click on.
          </p>
        </div>
      )}
    </section>
  );
}
