import { Fragment, useEffect, useState } from "react";
import type { MouseEvent } from "react";
import {
  Activity,
  CodeXml,
  Compass,
  House,
  Link2,
  LogOut,
  MousePointerClick,
  Plug,
  Plus,
  RefreshCw,
  Search,
  Settings as Gear,
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { useStore } from "../state/store.ts";
import { loadLinks } from "../state/links.ts";
import { navigate, routePath, tabs, useRoute } from "../state/route.ts";
import type { Tab } from "../state/route.ts";
import { useReport, demoLinks } from "../state/report.ts";
import type { Link, News, SampleLink } from "../types.ts";
import { week } from "../state/tips.ts";
import { ago, number } from "./report/format.ts";
import Steps from "./dash/Steps.tsx";
import ActivityLog from "./report/ActivityLog.tsx";
import Filters from "./report/Filters.tsx";
import type { Range } from "./report/HideBots.tsx";
import Button from "./kit/Button.tsx";
import IconButton from "./kit/IconButton.tsx";
import ReportPage from "./report/ReportPage.tsx";
import Confirm from "./Confirm.tsx";
import Modal from "./Modal.tsx";
import Campaign from "./Campaign.tsx";
import Empty from "./Empty.tsx";
import Library from "./Library.tsx";
import LinkHead from "./LinkHead.tsx";
import Palette from "./Palette.tsx";
import Skeleton from "./Skeleton.tsx";
import NewLink from "./NewLink.tsx";
import ApiTab from "./api/ApiTab.tsx";
import McpTab from "./api/McpTab.tsx";
import TurnedOff from "./api/TurnedOff.tsx";
import Settings from "./Settings.tsx";
import "./styles/shared.css";
import "./styles/dashboard.css";
import "./styles/dash-home.css";

const icons: Record<Tab, LucideIcon> = {
  Home: House,
  Links: Link2,
  Activity,
  API: CodeXml,
  MCP: Plug,
  Settings: Gear,
};
const about: Record<Exclude<Tab, "Home">, string> = {
  Links: "Every link you’ve saved, with its clicks.",
  Activity: "Your latest clicks, one by one.",
  API: "Create links and read clicks from your own code.",
  MCP: "Let an AI assistant make links and read your clicks.",
  Settings: "Your profile, password and how Snip works for you.",
};
const shortcut = /Mac|iPhone|iPad/.test(navigator.userAgent) ? "⌘K" : "Ctrl K";

type DashboardProps = {
  run: (action: () => Promise<void>) => Promise<void>;
  error: string;
  logout: () => Promise<void>;
};

/** The Home title answers "what happened since I was last here?" */
function headline(
  links: (Link | SampleLink)[],
  lifetime: number,
  news: News | null,
): [string, string] {
  if (!links.length)
    return ["Let’s get your first click", "Three steps, about a minute."];
  if (!lifetime)
    return [
      links.length === 1
        ? "Your link is ready to share"
        : "Your links are ready to share",
      "Clicks show up here as soon as someone opens one.",
    ];
  if (!news) {
    const recent = links.reduce((n, link) => n + week(link.daily).current, 0);
    return [
      `${recent ? number(recent) : "No"} ${recent === 1 ? "click" : "clicks"} in the last 7 days`,
      `${number(links.length)} ${links.length === 1 ? "link" : "links"}, ${number(lifetime)} clicks in total`,
    ];
  }
  const seen = `You were last here ${ago(news.since, Date.now())}.`;
  if (!news.clicks)
    return [
      "No new clicks since your last visit",
      seen + " Share a link again to get things moving.",
    ];
  return [
    `${number(news.clicks)} new ${news.clicks === 1 ? "click" : "clicks"} since your last visit`,
    news.top && links.length > 1
      ? `${seen} /s/${news.top.code} got the most, with ${number(news.top.clicks)}.`
      : seen,
  ];
}

export default function Dashboard({ run, error, logout }: DashboardProps) {
  const {
    links: owned,
    email,
    firstName,
    lastName,
    news,
    keys,
    apiEnabled,
    mcpEnabled,
  } = useStore();
  const account = email ?? "";
  const name = `${firstName} ${lastName}`.trim();
  const [preview, setPreview] = useState(false);
  const demo = preview;
  const links = demo ? demoLinks : owned;
  const { tab, link: code } = useRoute() ?? { tab: "Home", link: "" };
  const path = routePath({ tab, link: code });
  const [range, setRange] = useState<Range>({ days: 30, exclude: false });
  const [modal, setModal] = useState<{ code: string } | null>(null);
  const [creating, setCreating] = useState(false);
  const [newKey, setNewKey] = useState(false);
  const [busy, setBusy] = useState(false);
  const [finding, setFinding] = useState(false);
  const [leaving, setLeaving] = useState(false);
  useEffect(() => {
    function onKey(event: KeyboardEvent) {
      if (event.key.toLowerCase() !== "k" || !(event.metaKey || event.ctrlKey))
        return;
      event.preventDefault();
      // Leave an open dialog alone.
      if (!document.querySelector("dialog[open]")) setFinding(true);
    }
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);
  const one = links.find((item) => item.code === code);
  const selected = one?.code ?? "";
  // A link's own page lives under Links.
  const library = tab === "Links" && !code;
  const page = tab === "Links" && !!code;
  const home = tab === "Home";
  const on = { API: apiEnabled, MCP: mcpEnabled };
  const tool = tab === "API" || tab === "MCP" ? tab : null;
  // These pages are about the account, not its links.
  const plain = !!tool || tab === "Settings";
  // Settings sits with the account. What is turned off there leaves the list.
  const pages = tabs.filter(
    (label) => (label !== "API" && label !== "MCP") || on[label],
  );
  const main = pages.filter((label) => label !== "Settings");
  const developer = main.find((label) => label === "API" || label === "MCP");
  const lifetime = links.reduce((sum, item) => sum + item.clicks, 0);
  const [title, summary] = headline(links, lifetime, demo ? null : news);
  const { report: visible, days: covered, issue } = useReport({
    demo,
    enabled: !library && !plain && (page ? !!one?.clicks : lifetime > 0),
    code: selected,
    days: tab === "Activity" ? 90 : range.days,
    exclude: range.exclude,
    links,
    tab,
  });
  // Signing in at "/" or opening an unknown page settles on a real address.
  useEffect(() => navigate(path, true));
  useEffect(() => {
    const before = document.title;
    document.title = `${page ? "/s/" + code : tab} · Snip`;
    return () => {
      document.title = before;
    };
  }, [tab, page, code]);
  function go(next: Tab, link = "") {
    setCreating(false);
    navigate(routePath({ tab: next, link }));
    window.scrollTo(0, 0);
  }
  /** New links are made on the Links page, above the list. */
  function create() {
    go("Links");
    setCreating(true);
  }
  function follow(event: MouseEvent, next: Tab) {
    // Let the browser open new tabs and windows.
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)
      return;
    event.preventDefault();
    go(next, next === "Activity" ? selected : "");
  }
  async function refresh() {
    setBusy(true);
    await run(loadLinks);
    setBusy(false);
  }
  function inspect(next: string) {
    go("Links", next);
  }
  const exit = (
    <Button
      onClick={() => {
        setPreview(false);
        go(tab);
      }}
    >
      Exit demo
    </Button>
  );
  const reload = (
    <IconButton
      icon={RefreshCw}
      label="Refresh clicks"
      bordered
      spin={busy}
      disabled={busy}
      onClick={refresh}
    />
  );
  return (
    <div className="workspace">
      <aside className="sidebar">
        <div className="wordmark">
          <span>
            <Link2 />
          </span>
          Snip
        </div>
        <button
          className="find"
          aria-keyshortcuts="Meta+K Control+K"
          onClick={() => setFinding(true)}
        >
          <Search />
          <span>Find a page or link</span>
          <kbd aria-hidden="true">{shortcut}</kbd>
        </button>
        <nav>
          {main.map((label) => {
            const Icon = icons[label];
            return (
              <Fragment key={label}>
                {label === developer && <p className="nav-label">Developers</p>}
                <a
                  href={routePath({
                    tab: label,
                    link: label === "Activity" ? selected : "",
                  })}
                  aria-current={tab === label ? "page" : undefined}
                  onClick={(event) => follow(event, label)}
                >
                  <Icon />
                  <span>{label}</span>
                </a>
              </Fragment>
            );
          })}
        </nav>
        <div className="account">
          <span className="avatar" aria-hidden="true">
            {(name || account).slice(0, 1).toUpperCase()}
          </span>
          <span className="who" title={account}>
            {name && <b>{name}</b>}
            <span>{account}</span>
          </span>
          <a
            className="icon-button"
            href={routePath({ tab: "Settings", link: "" })}
            aria-label="Settings"
            title="Settings"
            aria-current={tab === "Settings" ? "page" : undefined}
            onClick={(event) => follow(event, "Settings")}
          >
            <Gear />
          </a>
          <IconButton
            icon={LogOut}
            label="Log out"
            onClick={() => setLeaving(true)}
          />
        </div>
      </aside>
      <main className="main">
        {page && one ? (
          <LinkHead
            link={one}
            back={() => go("Links")}
            tag={() => setModal({ code: one.code })}
            onDeleted={() =>
              navigate(routePath({ tab: "Links", link: "" }), true)
            }
          >
            {demo ? exit : reload}
          </LinkHead>
        ) : (
          <div className="page-head">
            <div className="page-title">
              <h1>{home ? title : page ? "Link not found" : tab}</h1>
              {demo && !plain && <span className="sample-badge">Sample data</span>}
              <p>
                {tab === "Home"
                  ? summary
                  : page
                    ? `/s/${code} isn’t one of your links.`
                    : about[tab]}
              </p>
            </div>
            <div className="head-actions">
              {demo && !plain && exit}
              {tool && on[tool] && keys?.some((key) => key.kind === tool.toLowerCase()) && (
                <Button
                  variant="primary"
                  icon={Plus}
                  onClick={() => setNewKey(true)}
                >
                  Create key
                </Button>
              )}
              {/* A new account gets one clear button, in the first step. */}
              {!demo && !plain && !(home && !links.length) && (
                <>
                  {reload}
                  <Button
                    variant="primary"
                    icon={Plus}
                    aria-expanded={library && creating}
                    onClick={
                      library && creating ? () => setCreating(false) : create
                    }
                  >
                    New link
                  </Button>
                </>
              )}
            </div>
          </div>
        )}
        <div className="content">
          {error && <p role="alert">{error}</p>}
          {tab === "Settings" ? (
            <Settings />
          ) : tool && !on[tool] ? (
            <TurnedOff key={tool} what={tool} />
          ) : tab === "API" ? (
            <ApiTab creating={newKey} setCreating={setNewKey} />
          ) : tab === "MCP" ? (
            <McpTab creating={newKey} setCreating={setNewKey} />
          ) : library ? (
            <>
              {creating && !demo && (
                <NewLink close={() => setCreating(false)} />
              )}
              <Library
                links={links}
                inspect={inspect}
                tag={(value) => setModal({ code: value })}
                create={create}
              />
            </>
          ) : page && !one ? (
            <Empty
              icon={Compass}
              title="Nothing at this address"
              text="The link may have been deleted, or its name is spelled differently."
              ghost="rows"
            >
              <Button onClick={() => go("Links")}>
                See all links
              </Button>
            </Empty>
          ) : home && !lifetime ? (
            <Steps
              latest={owned[0]}
              create={create}
              preview={() => setPreview(true)}
            />
          ) : page && !one?.clicks ? (
            <Empty
              icon={MousePointerClick}
              title="No clicks yet"
              text="Copy this link and share it. Clicks show up here with their source, country and device."
              ghost="chart"
            />
          ) : !lifetime ? (
            <Empty
              icon={Activity}
              title="Your clicks will be listed here"
              text={
                links.length
                  ? "Share a link, then come back to see where people came from."
                  : "Create a link and share it to see where people come from."
              }
              ghost="rows"
            >
              <Button onClick={() => setPreview(true)}>
                Explore sample data
              </Button>
            </Empty>
          ) : (
            <>
              {tab === "Activity" && (
                <Filters
                  links={links}
                  selected={selected}
                  pick={(next) =>
                    navigate(routePath({ tab, link: next }), true)
                  }
                  range={range}
                  setRange={setRange}
                />
              )}
              {issue && !demo && <p role="alert">{issue}</p>}
              {!visible ? (
                !issue && (
                  <Skeleton kind={tab === "Activity" ? "rows" : "report"} />
                )
              ) : tab === "Activity" ? (
                <ActivityLog
                  report={visible}
                  exclude={range.exclude}
                  inspect={inspect}
                />
              ) : (
                <ReportPage
                  key={selected}
                  report={visible}
                  days={covered}
                  range={range}
                  setRange={setRange}
                  links={links}
                  link={one}
                  inspect={inspect}
                  openLinks={() => go("Links")}
                  openActivity={() => go("Activity", selected)}
                />
              )}
            </>
          )}
        </div>
      </main>
      {finding && (
        <Palette
          links={links}
          pages={pages.map((label) => [label, icons[label]])}
          go={go}
          create={demo ? null : create}
          close={() => setFinding(false)}
        />
      )}
      {leaving && (
        <Confirm
          title="Log out?"
          action="Log out"
          variant="primary"
          onConfirm={logout}
          close={() => setLeaving(false)}
        >
          You’ll need your password to log in again. Your links keep working.
        </Confirm>
      )}
      {modal && (
        <Modal title="Tag campaign" close={() => setModal(null)}>
          <Campaign code={modal.code} />
        </Modal>
      )}
    </div>
  );
}
