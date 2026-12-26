import { useState } from "react";
import { Download } from "lucide-react";
import Plot from "./Plot.tsx";
import { exportCsv } from "./exportCsv.ts";
import type { Report } from "../../types.ts";

type TrendProps = {
  report: Report;
};

export default function Trend({ report }: TrendProps) {
  const [average, setAverage] = useState(true);
  return (
    <section className="sheet trend">
      <div className="box-head">
        <h2>Clicks over time</h2>
        <button className="quiet" onClick={() => exportCsv(report)}>
          <Download />
          Export CSV
        </button>
      </div>
      <div className="legend">
        <span>Clicks</span>
        <button aria-pressed={average} onClick={() => setAverage(!average)}>
          Daily average
        </button>
      </div>
      <Plot report={report} average={average} />
    </section>
  );
}
