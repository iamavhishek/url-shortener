import { useEffect, useRef, useState } from "react";
import type { ReactNode } from "react";
import {
  ArrowDown,
  Check,
  ChevronLeft,
  ChevronRight,
  Link2,
} from "lucide-react";
import { QRCodeSVG } from "qrcode.react";
import { demoLinks, useReport } from "../state/report.ts";
import type { Report } from "../types.ts";
import Spark from "./dash/Spark.tsx";
import IconButton from "./kit/IconButton.tsx";
import { nameFor, number, percentage } from "./report/format.ts";
import "./styles/slider.css";

const code = "summer-sale";
const stay = 5000;

type Slide = { title: string; text: string; art: ReactNode };

function slides(report: Report): Slide[] {
  const change = Math.round((report.total / report.previous - 1) * 100);
  const week = report.daily.slice(-7).reduce((sum, n) => sum + n, 0);
  const sources = (report.breakdown.sources ?? []).slice(0, 4);
  const top = report.breakdown.referrers?.[0];
  return [
    {
      title: "See every click",
      text: "Clicks per day, where people come from and what they use.",
      art: (
        <div className="art-report">
          <p>
            <b>/s/{code}</b>
            <small>Example</small>
          </p>
          <div>
            <span>Clicks in 30 days</span>
            <strong>
              {number(report.total)}
              <em>
                {change > 0 && "+"}
                {change}%
              </em>
            </strong>
          </div>
          <Spark values={report.daily} />
        </div>
      ),
    },
    {
      title: "Links people can read",
      text: "Pick your own name for a link, or get a short code.",
      art: (
        <div className="art-alias">
          <span>store.example/collections/summer?color=sand&amp;size=m&amp;ref=8f2</span>
          <ArrowDown />
          <b>
            <Link2 />
            /s/{code}
            <small>
              <Check />
              Copied
            </small>
          </b>
        </div>
      ),
    },
    {
      title: "A QR code for every link",
      text: "Show it, print it, or download it as PNG or SVG.",
      art: (
        <div className="art-qr">
          <QRCodeSVG value={location.origin} marginSize={2} />
        </div>
      ),
    },
    {
      title: "Know which post worked",
      text: "Tag a link for each place you share it, then compare them.",
      art: (
        <dl className="art-tags">
          {sources.map((item) => (
            <div key={item.name}>
              <dt>{nameFor("sources", item.name)}</dt>
              <dd>{number(item.count)}</dd>
              <i
                style={{ width: percentage(item.count, sources[0].count) }}
              />
            </div>
          ))}
        </dl>
      ),
    },
    {
      title: "Ask your AI assistant",
      text: "Connect Claude, Codex, Cursor and others to your links.",
      art: (
        <div className="art-chat">
          <p>How is {code} doing?</p>
          <p>
            It got <b>{number(week)} clicks</b> in 7 days.
            {top && ` Most people came from ${nameFor("referrers", top.name)}.`}
          </p>
        </div>
      ),
    },
  ];
}

/** What an account offers, one thing at a time, beside the login form. */
export default function FeatureSlider() {
  const { report } = useReport({
    demo: true,
    enabled: true,
    code,
    days: 30,
    exclude: false,
    links: demoLinks,
    tab: "",
  });
  const track = useRef<HTMLUListElement>(null);
  const [index, setIndex] = useState(0);
  // It moves by itself until the visitor does anything on the page.
  const [moving, setMoving] = useState(
    () => !window.matchMedia("(prefers-reduced-motion: reduce)").matches,
  );
  const items = report ? slides(report) : [];
  const count = items.length;
  function show(next: number) {
    const list = track.current;
    list?.scrollTo({
      left: ((next + count) % count) * list.clientWidth,
      behavior: "smooth",
    });
  }
  useEffect(() => {
    if (!moving || !count) return;
    const timer = setTimeout(() => {
      const list = track.current;
      list?.scrollTo({
        left: ((index + 1) % count) * list.clientWidth,
        behavior: "smooth",
      });
    }, stay);
    return () => clearTimeout(timer);
  }, [moving, index, count]);
  useEffect(() => {
    const stop = () => setMoving(false);
    window.addEventListener("pointerdown", stop);
    window.addEventListener("keydown", stop);
    return () => {
      window.removeEventListener("pointerdown", stop);
      window.removeEventListener("keydown", stop);
    };
  }, []);
  if (!count) return null;
  return (
    <section
      className="slider"
      aria-roledescription="carousel"
      aria-label="What you can do with Snip"
      onPointerEnter={() => setMoving(false)}
    >
      <ul
        ref={track}
        tabIndex={0}
        aria-label="Features"
        onScroll={(event) => {
          const list = event.currentTarget;
          setIndex(Math.round(list.scrollLeft / list.clientWidth));
        }}
      >
        {items.map((slide) => (
          <li key={slide.title}>
            <div className="slide-art" aria-hidden="true">
              {slide.art}
            </div>
            <h2>{slide.title}</h2>
            <p>{slide.text}</p>
          </li>
        ))}
      </ul>
      <div className="slider-bar">
        <div className="slider-dots">
          {items.map((slide, i) => (
            <button
              key={slide.title}
              type="button"
              aria-label={slide.title}
              aria-current={i === index ? "true" : undefined}
              onClick={() => show(i)}
            />
          ))}
        </div>
        <IconButton
          icon={ChevronLeft}
          label="Previous feature"
          bordered
          onClick={() => show(index - 1)}
        />
        <IconButton
          icon={ChevronRight}
          label="Next feature"
          bordered
          onClick={() => show(index + 1)}
        />
      </div>
    </section>
  );
}
