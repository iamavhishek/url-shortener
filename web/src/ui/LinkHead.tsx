import { useState } from "react";
import type { ReactNode } from "react";
import { ChevronLeft } from "lucide-react";
import type { Link, SampleLink } from "../types.ts";
import BlockedBadge from "./BlockedBadge.tsx";
import LinkMenu from "./LinkMenu.tsx";
import ShareButtons from "./ShareButtons.tsx";
import SiteIcon from "./SiteIcon.tsx";

type LinkHeadProps = {
  link: Link | SampleLink;
  back: () => void;
  tag: () => void;
  onDeleted: () => void;
  /** Buttons that every page has. */
  children: ReactNode;
};

/** The top of one link's own page. */
export default function LinkHead({
  link,
  back,
  tag,
  onDeleted,
  children,
}: LinkHeadProps) {
  const [error, setError] = useState("");
  const sample = "sample" in link;
  const short = link.url.replace(/^https?:\/\/(www\.)?/, "").replace(/\/$/, "");
  return (
    <div className="page-head link-head">
      <div className="link-title">
        <button className="back" onClick={back}>
          <ChevronLeft />
          All links
        </button>
        <SiteIcon url={link.url} sample={sample} />
        <div className="page-title">
          <h1>/{link.code}</h1>
          {sample && <span className="sample-badge">Sample data</span>}
          {!sample && link.blocked && <BlockedBadge />}
          <p className="link-dest" title={link.url}>
            {sample ? (
              short
            ) : (
              <a href={link.url} target="_blank" rel="noreferrer">
                {short}
              </a>
            )}
          </p>
        </div>
      </div>
      <div className="head-actions">
        {children}
        {!sample && (
          <>
            <LinkMenu
              code={link.code}
              blocked={link.blocked}
              tag={tag}
              onDeleted={onDeleted}
              bordered
            />
            <ShareButtons
              code={link.code}
              onError={setError}
              primary
              bordered
            />
          </>
        )}
      </div>
      {error && <p role="alert">{error}</p>}
    </div>
  );
}
