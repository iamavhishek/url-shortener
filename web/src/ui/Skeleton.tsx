import type { CSSProperties } from "react";
import { Link2 } from "lucide-react";
import { useRoute } from "../state/route.ts";
import "./styles/states.css";

/** One grey bar. A parent with .shimmer makes its bars move. */
function Bone({ w, h = 12 }: { w: number | string; h?: number }) {
  return <i className="bone" style={{ width: w, height: h } as CSSProperties} />;
}

const widths = [168, 132, 204, 148, 180, 124, 192, 156];

/** Table rows, for lists of links, clicks and keys. */
export function Rows({ count = 6 }: { count?: number }) {
  return (
    <div className="bone-rows">
      {widths.slice(0, count).map((w) => (
        <div key={w}>
          <Bone w={36} h={36} />
          <span>
            <Bone w={w} />
            <Bone w={w * 0.7} h={10} />
          </span>
          <Bone w={96} />
          <Bone w={56} />
        </div>
      ))}
    </div>
  );
}

function Panel({ rows }: { rows: number }) {
  return (
    <section className="sheet">
      <div className="box-head">
        <Bone w={96} />
      </div>
      <div className="bone-list">
        {widths.slice(0, rows).map((w) => (
          <div key={w}>
            <Bone w={w} />
            <Bone w={36} />
          </div>
        ))}
      </div>
    </section>
  );
}

function ReportBones() {
  return (
    <>
      <div className="home-grid">
        <section className="clicks">
          <div className="clicks-head">
            <div className="bone-total">
              <Bone w={140} />
              <Bone w={112} h={36} />
            </div>
          </div>
          <div className="bone-plot">
            <Bone w="100%" h={150} />
          </div>
          <div className="clicks-stats">
            {[0, 1, 2, 3].map((i) => (
              <div key={i}>
                <Bone w={64} h={10} />
                <Bone w={44} h={18} />
              </div>
            ))}
          </div>
        </section>
        <Panel rows={5} />
        <Panel rows={5} />
        <Panel rows={3} />
      </div>
      <div className="report-grid">
        <Panel rows={3} />
        <Panel rows={3} />
        <Panel rows={3} />
      </div>
    </>
  );
}

/** Stands in for content that is on its way, in the same shape. */
export default function Skeleton({ kind }: { kind: "report" | "rows" }) {
  return (
    <div className="shimmer" role="status">
      <span className="sr-only">Loading…</span>
      {kind === "report" ? <ReportBones /> : <Rows />}
    </div>
  );
}

/** The whole page while the session is checked, before anything is known. */
export function Boot({ signedIn }: { signedIn: boolean }) {
  const route = useRoute();
  const mark = (
    <div className="wordmark">
      <span>
        <Link2 />
      </span>
      Snip
    </div>
  );
  if (!route && !signedIn)
    return (
      <div className="home boot-home shimmer" role="status">
        <span className="sr-only">Loading…</span>
        {mark}
        <div className="home-sheet">
          <div className="bone-total">
            <Bone w="78%" h={48} />
            <Bone w="62%" h={48} />
            <Bone w="70%" h={16} />
          </div>
          <div className="bone-total">
            <Bone w="30%" />
            <Bone w="100%" h={46} />
            <Bone w="30%" />
            <Bone w="100%" h={46} />
            <Bone w="100%" h={46} />
          </div>
        </div>
      </div>
    );
  const report =
    !route || route.tab === "Home" || (route.tab === "Links" && !!route.link);
  return (
    <div className="workspace">
      <aside className="sidebar shimmer" aria-hidden="true">
        {mark}
        <nav>
          {[72, 60, 84, 48].map((w) => (
            <div key={w} className="bone-nav">
              <Bone w={16} h={16} />
              <Bone w={w} />
            </div>
          ))}
        </nav>
      </aside>
      <main className="main">
        <div className="page-head shimmer" aria-hidden="true">
          <div className="bone-total">
            <Bone w={260} h={24} />
            <Bone w={200} />
          </div>
        </div>
        <div className="content">
          <Skeleton kind={report ? "report" : "rows"} />
        </div>
      </main>
    </div>
  );
}
