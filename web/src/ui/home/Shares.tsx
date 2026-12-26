import { nameFor, percentage, titles } from "../report/format.ts";
import type { BreakdownKey, Report } from "../../types.ts";

type SharesProps = {
  report: Report;
  metric: BreakdownKey;
};

export default function Shares({ report, metric }: SharesProps) {
  const items = (report.breakdown[metric] ?? []).slice(0, 4);
  return (
    <div className="shares">
      <h4>{titles[metric]}</h4>
      <dl>
        {items.map((item) => (
          <div key={item.name}>
            <dt>{nameFor(metric, item.name)}</dt>
            <dd>{percentage(item.count, report.total)}</dd>
            <i
              aria-hidden="true"
              style={{ width: percentage(item.count, report.total) }}
            />
          </div>
        ))}
      </dl>
    </div>
  );
}
