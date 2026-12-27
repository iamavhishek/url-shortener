import { useState } from "react";
import { ArrowDownRight, ArrowUpRight, Download, MousePointerClick } from "lucide-react";
import type { Days, Report } from "../../types.ts";
import Empty from "../Empty.tsx";
import Button from "../kit/Button.tsx";
import Select from "../kit/Select.tsx";
import HideBots from "./HideBots.tsx";
import type { RangeProps } from "./HideBots.tsx";
import { curve } from "./curve.ts";
import { exportCsv } from "./exportCsv.ts";
import { date, day, number, period } from "./format.ts";

type ClicksPanelProps = RangeProps & {
  report: Report;
  days: Days;
  /** Every click ever counted, including those before this report. */
  lifetime: number;
};

const ranges: { value: Days; label: string }[] = [
  { value: 7, label: "Last 7 days" },
  { value: 30, label: "Last 30 days" },
  { value: 90, label: "Last 90 days" },
  { value: "all", label: "All time" },
];
const clicks = (n: number) => `${number(n)} ${n === 1 ? "click" : "clicks"}`;

/** How many clicks, and how they moved. */
export default function ClicksPanel({
  report,
  days,
  lifetime,
  range,
  setRange,
}: ClicksPanelProps) {
  const [picked, setPicked] = useState<number | null>(null);
  const { daily, start, total, previous } = report;
  const last = daily.length - 1;
  // A shorter report can arrive while the pointer rests on a later day.
  const point = picked !== null && picked <= last ? picked : null;
  const shown = point ?? last;
  const peak = Math.max(...daily);
  const average = total / daily.length;
  const top = Math.max(peak, 1) * 1.08;
  const x = (i: number) => (i / last) * 100;
  const y = (n: number) => 100 - (100 * n) / top;
  const line = curve(daily.map((n, i) => [x(i), y(n)]));
  const change = previous ? Math.round((total / previous - 1) * 100) : 0;
  const Arrow = change < 0 ? ArrowDownRight : ArrowUpRight;
  const ticks =
    last === 6
      ? daily.map((_, i) => i)
      : [0, 1, 2, 3, 4].map((i) => Math.round((i * last) / 4));
  const all = days === "all";
  const first = Math.max(0, daily.findIndex((n) => n > 0));
  /** Names the year too once the chart spans more than one. */
  const when = (i: number) =>
    day(date(start, i)) +
    (last >= 365 ? `, ${date(start, i).getUTCFullYear()}` : "");
  function tick(i: number) {
    if (i === last) return "Today";
    const at = date(start, i);
    if (last > 6) return when(i);
    return at.toLocaleDateString("en-US", {
      weekday: "short",
      timeZone: "UTC",
    });
  }
  const stats = [
    ["Today", number(daily[last]), `${number(daily[last - 1])} yesterday`],
    [
      "Best day",
      number(peak),
      peak ? when(daily.indexOf(peak)) : "No clicks yet",
    ],
    ["Daily average", average.toLocaleString("en-US", {
        maximumFractionDigits: average < 10 ? 1 : 0,
      }), ""],
    all
      ? [
          "Days with clicks",
          number(daily.filter((n) => n > 0).length),
          `of ${number(daily.length - first)}`,
        ]
      : ["All time", number(lifetime), ""],
  ];
  return (
    <section className="clicks" aria-labelledby="clicks-title">
      <div className="clicks-head">
        <div>
          <h2 id="clicks-title">Clicks {all ? "of all time" : period(days)}</h2>
          <p className="clicks-total">
            <b>{number(total)}</b>
            {change !== 0 && (
              <span className={change > 0 ? "delta" : "delta down"}>
                <Arrow aria-hidden="true" />
                {number(Math.abs(change))}%
                <span className="sr-only">{change > 0 ? " up" : " down"}</span>
              </span>
            )}
            <span>
              {all
                ? total > 0 && `Since ${when(first)}`
                : previous
                ? `${number(previous)} in the ${daily.length} days before`
                : `None in the ${daily.length} days before`}
            </span>
          </p>
        </div>
        <div className="clicks-tools">
          <HideBots range={range} setRange={setRange} />
          <Select
            label="Date range"
            value={range.days}
            options={ranges}
            onChange={(days) => setRange({ ...range, days })}
          />
          <Button icon={Download} onClick={() => exportCsv(report)}>
            Export CSV
          </Button>
        </div>
      </div>
      {total ? (
        <>
          <div
            className="clicks-plot"
            aria-hidden="true"
            onPointerLeave={() => setPicked(null)}
            onPointerMove={(event) => {
              const box = event.currentTarget.getBoundingClientRect();
              const at = Math.round((last * (event.clientX - box.left)) / box.width);
              setPicked(Math.max(0, Math.min(last, at)));
            }}
          >
            <svg viewBox="0 0 100 100" preserveAspectRatio="none">
              <defs>
                <linearGradient id="clicks-fill" x1="0" x2="0" y1="0" y2="1">
                  <stop offset="0" stopColor="var(--data)" stopOpacity="0.14" />
                  <stop offset="1" stopColor="var(--data)" stopOpacity="0" />
                </linearGradient>
              </defs>
              <path fill="url(#clicks-fill)" d={line + " L100 100 L0 100Z"} />
              <path
                className="clicks-average"
                d={`M0 ${y(average)} H100`}
                vectorEffect="non-scaling-stroke"
              />
              <path
                className="clicks-line"
                d={line}
                vectorEffect="non-scaling-stroke"
              />
            </svg>
            {point !== null && (
              <i className="clicks-rule" style={{ left: x(point) + "%" }} />
            )}
            <i
              className="clicks-dot"
              style={{ left: x(shown) + "%", top: y(daily[shown]) + "%" }}
            />
            {point !== null && (
              <div
                className="clicks-tip"
                style={{
                  left: x(point) + "%",
                  transform: `translateX(${-x(point)}%)`,
                }}
              >
                <span>{when(point)}</span>
                <b>{clicks(daily[point])}</b>
              </div>
            )}
          </div>
          <ol className="clicks-days" aria-hidden="true">
            {ticks.map((i) => (
              <li key={i}>{tick(i)}</li>
            ))}
          </ol>
          <ol className="sr-only">
            {daily.map((count, i) => (
              <li key={i}>
                {when(i)}: {clicks(count)}
              </li>
            ))}
          </ol>
          <dl className="clicks-stats">
            {stats.map(([name, value, detail]) => (
              <div key={name}>
                <dt className={name === "Daily average" ? "dashed" : undefined}>
                  {name}
                </dt>
                <dd>
                  {value}
                  {detail && <small>{detail}</small>}
                </dd>
              </div>
            ))}
          </dl>
        </>
      ) : (
        <Empty
          icon={MousePointerClick}
          title={all ? "No clicks to show" : `No clicks ${period(days)}`}
          text={
            range.exclude
              ? "Likely bots are hidden. Turn off Hide bots to count every click."
              : all
                ? "The clicks on record came before Snip kept details for each one."
                : `Earlier clicks: ${number(lifetime)}. Share a link again to get things moving.`
          }
          ghost="chart"
        >
          {!all && (
            <Button
              onClick={() => setRange({ ...range, days: "all" })}
            >
              Show all time
            </Button>
          )}
        </Empty>
      )}
    </section>
  );
}
