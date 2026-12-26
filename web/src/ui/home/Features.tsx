import type { ReactNode } from "react";
import {
  Bot,
  CalendarRange,
  ChartNoAxesColumn,
  Copy,
  Download,
  Infinity as Forever,
  Link2,
  PenLine,
  Search,
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { demoLinks, useReport } from "../../state/report.ts";
import { nameFor, number } from "../report/format.ts";
import Shares from "./Shares.tsx";

type Feature = [LucideIcon, string, string];

const everyone: Feature[] = [
  [Link2, "Shorten any web address", "Your short link works right away."],
  [PenLine, "Custom alias", "Pick a name people can read, or get a short code."],
  [Copy, "Copy with one click", "Every link you make is listed under the form."],
  [Forever, "Links that don’t expire", "They keep working after you close the page."],
];

const more: Feature[] = [
  [
    ChartNoAxesColumn,
    "Click reports",
    "See clicks per day for all your links or just one.",
  ],
  [
    CalendarRange,
    "7, 30 or 90 days",
    "Pick a period and compare it with the one before.",
  ],
  [Bot, "Bot filter", "Leave likely bots out to get closer to real visitors."],
  [Download, "CSV export", "Download any report for your spreadsheet."],
];

function FeatureList({ items }: { items: Feature[] }) {
  return items.map(([Icon, name, text]) => (
    <li key={name}>
      <Icon aria-hidden="true" />
      <h3>{name}</h3>
      <p>{text}</p>
    </li>
  ));
}

type TileProps = {
  title: string;
  text: string;
  wide?: boolean;
  children: ReactNode;
};

function Tile({ title, text, wide, children }: TileProps) {
  return (
    <article className={wide ? "tile wide" : "tile"}>
      <div className="tile-view">{children}</div>
      <div className="tile-text">
        <h3>{title}</h3>
        <p>{text}</p>
      </div>
    </article>
  );
}

export default function Features() {
  const { report } = useReport({
    demo: true,
    enabled: true,
    code: "",
    days: 30,
    exclude: false,
    links: demoLinks,
    tab: "",
  });
  return (
    <>
      <section className="facts" aria-label="Free without an account">
        <ul className="home-wrap">
          <FeatureList items={everyone} />
        </ul>
      </section>
      <section id="features" className="home-wrap home-section">
        <div className="section-head">
          <h2>Do more with a free account</h2>
          <p>
            Keep the links you create while signed in and learn how people use
            them. The links and numbers below are examples.
          </p>
        </div>
        {report && (
          <div className="tiles">
            <Tile
              wide
              title="Saved links"
              text="Keep every link in one list. Search it, sort it and delete what you no longer need."
            >
              <div className="mini mini-links">
                <div className="mini-search">
                  <Search aria-hidden="true" />
                  Search links
                </div>
                {demoLinks.slice(0, 3).map((link) => (
                  <div key={link.code}>
                    <b>/s/{link.code}</b>
                    <span>{link.url}</span>
                    <em>{number(link.clicks)}</em>
                  </div>
                ))}
              </div>
            </Tile>
            <Tile
              title="Campaign tags"
              text="Tag a link for each place you share it, then compare them."
            >
              <div className="mini mini-tags">
                {(report.breakdown.sources ?? []).slice(0, 4).map((item) => (
                  <div key={item.name}>
                    <span>utm_source={item.name}</span>
                    <em>{number(item.count)}</em>
                  </div>
                ))}
              </div>
            </Tile>
            <Tile
              title="Where clicks come from"
              text="See referring sites, devices, browsers and approximate locations."
            >
              <div className="mini">
                <Shares report={report} metric="cities" />
              </div>
            </Tile>
            <Tile
              wide
              title="Recent clicks"
              text="Look through the latest 25 clicks, with the time and details of each one."
            >
              <div className="mini mini-clicks">
                {report.recent.slice(0, 5).map((visit) => (
                  <div key={visit.time}>
                    <b>/s/{visit.code}</b>
                    <span>{nameFor("referrers", visit.referrer)}</span>
                    <span>{visit.city}</span>
                    <span>{visit.device}</span>
                  </div>
                ))}
              </div>
            </Tile>
          </div>
        )}
        <ul className="more-features">
          <FeatureList items={more} />
        </ul>
      </section>
    </>
  );
}
