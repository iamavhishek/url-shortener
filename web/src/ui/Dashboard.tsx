import { useState } from "react";
import {
  Activity,
  LayoutDashboard,
  Link2,
  LogOut,
  Plus,
  RefreshCw,
  CalendarDays,
  Tag,
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { useStore } from "../state/store.ts";
import { loadLinks } from "../state/links.ts";
import { useReport, demoLinks } from "../state/report.ts";
import type { Days } from "../types.ts";
import Overview from "./report/Overview.tsx";
import ActivityLog from "./report/ActivityLog.tsx";
import Modal from "./Modal.tsx";
import Campaign from "./Campaign.tsx";
import Library from "./Library.tsx";
import Shortener from "./Shortener.tsx";
import "./styles/dashboard.css";

const tabs: [string, LucideIcon][] = [
  ["Overview", LayoutDashboard],
  ["Links", Link2],
  ["Activity", Activity],
];
const rangeOptions: Days[] = [7, 30, 90];

type DashboardProps = {
  run: (action: () => Promise<void>) => Promise<void>;
  error: string;
  logout: () => Promise<void>;
};

type ModalState = null | "create" | { code: string };

export default function Dashboard({ run, error, logout }: DashboardProps) {
  const { links: owned, email } = useStore();
  const account = email ?? "";
  const [preview, setPreview] = useState(false);
  const demo = preview;
  const links = demo ? demoLinks : owned;
  const [tab, setTab] = useState("Overview");
  const [days, setDays] = useState<Days>(30);
  const [code, setCode] = useState("");
  const [exclude, setExclude] = useState(false);
  const [modal, setModal] = useState<ModalState>(null);
  const [busy, setBusy] = useState(false);
  const selected = links.some((item) => item.code === code) ? code : "";
  const library = tab === "Links";
  const { report: visible, issue } = useReport({
    demo,
    enabled: !library,
    code: selected,
    days,
    exclude,
    links,
    tab,
  });
  async function refresh() {
    setBusy(true);
    await run(loadLinks);
    setBusy(false);
  }
  function inspect(next: string) {
    setCode(next);
    setTab("Overview");
    window.scrollTo(0, 0);
  }
  const lifetime = links.reduce((sum, item) => sum + item.clicks, 0);
  return (
    <div className="workspace">
      <aside className="sidebar">
        <div className="wordmark">
          <span>
            <Link2 />
          </span>
          Snip
        </div>
        <nav>
          {tabs.map(([label, Icon]) => (
            <button
              key={label}
              aria-current={tab === label ? "page" : undefined}
              onClick={() => setTab(label)}
            >
              <Icon />
              {label}
            </button>
          ))}
        </nav>
        <div className="account user">
          <span className="email" title={account}>
            {account}
          </span>
          <button
            className="logout"
            onClick={() => run(logout)}
            title="Log out"
            aria-label="Log out"
          >
            <LogOut />
          </button>
        </div>
      </aside>
      <main className="main">
        <div className="content">
          <div className="page-head">
            <div>
              <div className="page-title">
                <h1>{tab === "Overview" ? "Link analytics" : tab}</h1>
                {demo && <span className="sample-badge">Sample data</span>}
              </div>
              <p className="subtitle">
                {demo
                  ? tab === "Links"
                    ? "Select a sample link to explore its analytics."
                    : tab === "Activity"
                      ? "Explore individual visits across your sample links."
                      : "Compare link performance across devices, sources and locations."
                  : links.length +
                    " saved " +
                    (links.length === 1 ? "link" : "links") +
                    " · " +
                    lifetime.toLocaleString() +
                    " lifetime clicks"}
              </p>
            </div>
            <div className="head-actions">
              {preview && (
                <button
                  className="quiet"
                  onClick={() => {
                    setPreview(false);
                    setCode("");
                  }}
                >
                  Exit demo
                </button>
              )}
              {!demo && (
                <button
                  className="square"
                  title="Refresh clicks"
                  aria-label="Refresh clicks"
                  disabled={busy}
                  onClick={refresh}
                >
                  <RefreshCw
                    className={busy ? "motion-safe:animate-spin" : ""}
                  />
                </button>
              )}
              <button className="primary" onClick={() => setModal("create")}>
                <Plus />
                New link
              </button>
            </div>
          </div>
          {error && <p role="alert">{error}</p>}
          {library ? (
            <Library
              links={links}
              inspect={inspect}
              tag={(value) => setModal({ code: value })}
            />
          ) : (
            <>
              <div className="filters">
                <label>
                  <Link2 />
                  <select
                    value={selected}
                    aria-label="Filter by link"
                    onChange={(e) => setCode(e.target.value)}
                  >
                    <option value="">All links</option>
                    {links.map((item) => (
                      <option key={item.code} value={item.code}>
                        /s/{item.code}
                      </option>
                    ))}
                  </select>
                </label>
                <label>
                  <CalendarDays />
                  <select
                    aria-label="Date range"
                    value={days}
                    onChange={(e) =>
                      setDays(
                        rangeOptions.find(
                          (n) => String(n) === e.target.value,
                        ) ?? days,
                      )
                    }
                  >
                    {rangeOptions.map((n) => (
                      <option key={n} value={n}>
                        Last {n} days
                      </option>
                    ))}
                  </select>
                </label>
                <label className="bots">
                  <input
                    type="checkbox"
                    checked={exclude}
                    onChange={(e) => setExclude(e.target.checked)}
                  />
                  Exclude likely bots
                </label>
                {selected && !demo && (
                  <button
                    className="quiet"
                    onClick={() => setModal({ code: selected })}
                  >
                    <Tag />
                    Tag campaign
                  </button>
                )}
              </div>
              {!links.length && (
                <section className="sheet first-link">
                  <div>
                    <strong>Your first saved link will appear here.</strong>
                    <p>Choose New link to start tracking clicks.</p>
                  </div>
                  <button className="quiet" onClick={() => setPreview(true)}>
                    Explore sample data
                  </button>
                </section>
              )}
              {issue && !demo ? (
                <p role="alert">{issue}</p>
              ) : !visible ? (
                <p className="blank" role="status">
                  Loading analytics…
                </p>
              ) : tab === "Overview" ? (
                <Overview report={visible} inspect={inspect} />
              ) : (
                <ActivityLog report={visible} inspect={inspect} />
              )}
            </>
          )}
        </div>
      </main>
      {modal && (
        <Modal
          title={modal === "create" ? "New link" : "Tag campaign"}
          close={() => setModal(null)}
        >
          {modal === "create" ? (
            <Shortener
              onCreated={() => {
                setPreview(false);
                setCode("");
                setTab("Links");
                setModal(null);
              }}
            />
          ) : (
            <Campaign code={modal.code} />
          )}
        </Modal>
      )}
    </div>
  );
}
