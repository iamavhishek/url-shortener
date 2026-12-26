import { useState } from "react";
import { Copy, Check, Trash2, ChartNoAxesColumn, Tag } from "lucide-react";
import { useStore } from "../state/store.ts";
import { remove } from "../state/links.ts";
import { errorMessage } from "../state/errors.ts";
import type { Link } from "../types.ts";

function createdLabel(value: string): string {
  if (!value) return "";
  const time = Date.parse(value);
  if (Number.isNaN(time)) return "";
  return new Date(time).toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    year: "numeric",
    timeZone: "UTC",
  });
}

type LinkRowProps = {
  item: Link;
  inspect?: (code: string) => void;
  tag?: (code: string) => void;
};

export default function LinkRow({ item, inspect, tag }: LinkRowProps) {
  const signedIn = useStore((s) => !!s.email);
  const [copied, setCopied] = useState(false);
  const [error, setError] = useState("");
  const short = location.origin + "/s/" + item.code;
  async function copy() {
    try {
      await navigator.clipboard.writeText(short);
      setCopied(true);
      setError("");
      setTimeout(() => setCopied(false), 1800);
    } catch {
      setError("Select the short URL to copy it manually.");
    }
  }
  return (
    <li>
      <div className={signedIn ? "link-content link-row" : "link-row"}>
        <div className="link-main">
          <a href={short} target="_blank" rel="noreferrer">
            {short.replace(/^https?:\/\//, "")}
          </a>
        </div>
        <p className="link-dest" title={item.url}>
          {item.url}
        </p>
        {signedIn && (
          <>
            <span className="link-clicks" title="Clicks">
              {item.clicks}
            </span>
            <span className="link-created">{createdLabel(item.created)}</span>
          </>
        )}
        <div className="link-actions">
          <button
            className="copy"
            onClick={copy}
            aria-label={copied ? "Copied" : "Copy link"}
            title={copied ? "Copied" : "Copy link"}
          >
            {copied ? <Check /> : <Copy />}
            <span>{copied ? "Copied" : "Copy"}</span>
          </button>
          {signedIn && (
            <>
              <button
                type="button"
                className="row-action"
                aria-label="View analytics"
                title="View analytics"
                onClick={() => inspect?.(item.code)}
              >
                <ChartNoAxesColumn />
              </button>
              <button
                type="button"
                className="row-action"
                aria-label="Tag campaign"
                title="Tag campaign"
                onClick={() => tag?.(item.code)}
              >
                <Tag />
              </button>
              <button
                type="button"
                className="row-action"
                aria-label="Delete link"
                title="Delete link"
                onClick={() => {
                  if (
                    confirm(
                      "Delete " + short + "? This link will stop working.",
                    )
                  )
                    remove(item.code).catch((e: unknown) =>
                      setError(errorMessage(e)),
                    );
                }}
              >
                <Trash2 />
              </button>
            </>
          )}
        </div>
      </div>
      {error && <p role="alert">{error}</p>}
    </li>
  );
}
