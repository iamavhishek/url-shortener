import { curve } from "../report/curve.ts";

/** A small two-week trend. The numbers beside it carry the meaning. */
export default function Spark({ values }: { values: number[] }) {
  const peak = Math.max(...values, 1);
  const line = curve(
    values.map((n, i) => [(i / (values.length - 1)) * 100, 26 - (24 * n) / peak]),
  );
  return (
    <svg
      className={values.some(Boolean) ? "spark" : "spark flat"}
      viewBox="0 0 100 28"
      preserveAspectRatio="none"
      aria-hidden="true"
    >
      <path className="spark-area" d={line + " L100 28 L0 28Z"} />
      <path
        className="spark-line"
        d={line}
        vectorEffect="non-scaling-stroke"
      />
    </svg>
  );
}
