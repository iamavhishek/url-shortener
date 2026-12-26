import { useState } from "react";
import { number, date, day } from "./format.ts";
import type { Report } from "../../types.ts";

type PlotProps = {
  report: Report;
  average?: boolean;
};

export default function Plot({ report, average = false }: PlotProps) {
  const { daily, start, total } = report;
  const [point, setPoint] = useState<number | null>(null);
  const last = daily.length - 1;
  const peak = Math.max(...daily);
  const step = 10 ** Math.max(0, Math.floor(Math.log10(peak / 4 || 1)));
  const max = Math.max(4, Math.ceil(peak / (4 * step)) * 4 * step);
  const x = (i: number) => (i / last) * 100;
  const y = (n: number) => 100 - (100 * n) / max;
  const path = daily
    .map((n, i) => (i ? "L" : "M") + x(i) + " " + y(n))
    .join(" ");
  const mean = total / daily.length;
  return (
    <div className="plot" onMouseLeave={() => setPoint(null)}>
      {[0, 1, 2, 3, 4].map((i) => (
        <div key={i} className="gridline" style={{ top: i * 25 + "%" }}>
          <span>{number((max * (4 - i)) / 4)}</span>
        </div>
      ))}
      <svg
        viewBox="0 0 100 100"
        preserveAspectRatio="none"
        aria-hidden="true"
      >
        <path className="trend-area" d={path + " L100 100 L0 100Z"} />
        {average && total > 0 && (
          <line
            className="trend-avg"
            x1="0"
            x2="100"
            y1={y(mean)}
            y2={y(mean)}
            vectorEffect="non-scaling-stroke"
          />
        )}
        <path
          className="trend-line"
          d={path}
          vectorEffect="non-scaling-stroke"
        />
      </svg>
      {[0, 1, 2, 3, 4].map((i) => {
        const idx = Math.round((last * i) / 4);
        return (
          <span className="tick" key={i} style={{ left: x(idx) + "%" }}>
            {day(date(start, idx))}
          </span>
        );
      })}
      <input
        type="range"
        aria-label="Explore daily clicks"
        aria-valuetext={
          day(date(start, point ?? last)) +
          ", " +
          daily[point ?? last] +
          " clicks"
        }
        min={0}
        max={last}
        value={point ?? last}
        onChange={(e) => setPoint(+e.target.value)}
        onFocus={() => setPoint(last)}
        onBlur={() => setPoint(null)}
        onPointerMove={(e) => {
          const box = e.currentTarget.getBoundingClientRect();
          setPoint(
            Math.max(
              0,
              Math.min(
                last,
                Math.round((last * (e.clientX - box.left)) / box.width),
              ),
            ),
          );
        }}
      />
      {total > 0 && (
        <div
          className="plot-marker endpoint"
          style={{ left: "100%", top: y(daily[last]) + "%" }}
        />
      )}
      {point !== null && (
        <div
          className="plot-marker"
          style={{ left: x(point) + "%", top: y(daily[point]) + "%" }}
        >
          <span
            style={{
              transform:
                point > last * 0.65
                  ? "translateX(-100%)"
                  : point < last * 0.35
                    ? ""
                    : "translateX(-50%)",
            }}
          >
            {day(date(start, point))} · {number(daily[point])}
          </span>
        </div>
      )}
      {!total && <span className="no-traffic">No clicks in this period</span>}
    </div>
  );
}
