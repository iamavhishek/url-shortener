import { demoLinks, useReport } from "../../state/report.ts";
import { number } from "../report/format.ts";
import Plot from "../report/Plot.tsx";
import Shares from "./Shares.tsx";

const code = "summer-sale";

export default function ExampleReport() {
  const { report } = useReport({
    demo: true,
    enabled: true,
    code,
    days: 30,
    exclude: false,
    links: demoLinks,
    tab: "",
  });
  if (!report) return null;
  const { daily, previous, total } = report;
  const change = previous ? Math.round((total / previous - 1) * 100) : 0;
  const stats = [
    ["Clicks in 30 days", number(total)],
    ["Compared with the 30 days before", (change > 0 ? "+" : "") + change + "%"],
    ["Daily average", number(Math.round(total / daily.length))],
    ["Best day", number(Math.max(...daily))],
  ];
  return (
    <figure className="example">
      <figcaption>
        <b>/s/{code}</b>
        <span>Example report</span>
      </figcaption>
      <dl className="example-stats">
        {stats.map(([label, value]) => (
          <div key={label}>
            <dt>{label}</dt>
            <dd>{value}</dd>
          </div>
        ))}
      </dl>
      <div className="example-chart">
        <h3>Clicks per day</h3>
        <div className="example-plot">
          <Plot report={report} />
        </div>
      </div>
      <div className="example-shares">
        <Shares report={report} metric="referrers" />
        <Shares report={report} metric="devices" />
        <Shares report={report} metric="countries" />
      </div>
    </figure>
  );
}
