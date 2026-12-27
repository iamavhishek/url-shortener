import { useState } from "react";
import type { ReactNode } from "react";
import { routePath } from "../state/route.ts";
import type { Link, SampleLink } from "../types.ts";
import { number } from "./report/format.ts";
import BlockedBadge from "./BlockedBadge.tsx";
import LinkMenu from "./LinkMenu.tsx";
import ShareButtons from "./ShareButtons.tsx";
import SiteIcon from "./SiteIcon.tsx";
import Spark from "./dash/Spark.tsx";

function createdLabel(value: string): string {
  const time = Date.parse(value);
  if (Number.isNaN(time)) return "";
  return new Date(time).toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    year: "numeric",
    timeZone: "UTC",
  });
}

type LinkNameProps = {
  url: string;
  sample?: boolean;
  children: ReactNode;
};

function LinkName({ url, sample, children }: LinkNameProps) {
  const short = url.replace(/^https?:\/\/(www\.)?/, "").replace(/\/$/, "");
  return (
    <span className="link-name">
      <SiteIcon url={url} sample={sample} />
      <span className="link-main">
        {children}
        <span className="link-dest" title={url}>
          {short}
        </span>
      </span>
    </span>
  );
}

type RowProps<T> = {
  item: T;
  inspect: (code: string) => void;
};

export function SampleRow({ item, inspect }: RowProps<SampleLink>) {
  return (
    <li>
      <button
        className="table-row links-table sample-link"
        onClick={() => inspect(item.code)}
      >
        <LinkName url={item.url} sample>
          <strong>/{item.code}</strong>
        </LinkName>
        <span className="link-stats">
          <Spark values={item.daily} />
          <span className="link-clicks">{number(item.clicks)}</span>
        </span>
        <span className="link-created" />
        <span className="link-actions">View report</span>
      </button>
    </li>
  );
}

export default function SavedLink({
  item,
  inspect,
  tag,
}: RowProps<Link> & { tag: (code: string) => void }) {
  const [error, setError] = useState("");
  const clicks = number(item.clicks);
  return (
    <li>
      <div className="table-row links-table link-row">
        <LinkName url={item.url}>
          <a
            href={routePath({ tab: "Links", link: item.code })}
            title="View analytics"
            onClick={(event) => {
              // Let the browser open new tabs and windows.
              if (event.metaKey || event.ctrlKey || event.shiftKey) return;
              event.preventDefault();
              inspect(item.code);
            }}
          >
            /{item.code}
          </a>
          {item.blocked && <BlockedBadge />}
        </LinkName>
        <button
          className="link-stats"
          aria-label={`${clicks} ${item.clicks === 1 ? "click" : "clicks"}, view analytics`}
          title="View analytics"
          onClick={() => inspect(item.code)}
        >
          <Spark values={item.daily} />
          <span className="link-clicks">{clicks}</span>
        </button>
        <span className="link-created">{createdLabel(item.created)}</span>
        <div className="link-actions">
          <ShareButtons code={item.code} onError={setError} />
          <LinkMenu
            code={item.code}
            blocked={item.blocked}
            inspect={() => inspect(item.code)}
            tag={() => tag(item.code)}
          />
        </div>
      </div>
      {error && <p role="alert">{error}</p>}
    </li>
  );
}
