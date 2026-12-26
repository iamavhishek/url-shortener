import { useState } from "react";
import type { FormEvent } from "react";
import {
  ArrowRight,
  Link2,
  X,
  ChevronDown,
  PenLine,
  Clipboard,
} from "lucide-react";
import { useStore } from "../state/store.ts";
import { shorten } from "../state/links.ts";
import { errorMessage } from "../state/errors.ts";

type ShortenerProps = {
  /** Shows captions and keeps the optional alias field open. */
  expanded?: boolean;
  onCreated?: () => void;
};

export default function Shortener({
  expanded = false,
  onCreated,
}: ShortenerProps) {
  const [alias, setAlias] = useState(false);
  const [url, setUrl] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const ready = useStore((s) => s.ready);
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    setBusy(true);
    setError("");
    try {
      const aliasValue = new FormData(form).get("alias");
      await shorten({
        url,
        alias: typeof aliasValue === "string" ? aliasValue : "",
      });
      form.reset();
      setUrl("");
      setAlias(false);
      onCreated?.();
    } catch (err: unknown) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }
  async function paste() {
    try {
      setUrl(await navigator.clipboard.readText());
      setError("");
    } catch {
      setError(
        "Paste directly into the URL field using your keyboard or device menu.",
      );
    }
  }
  return (
    <form className="panel shortener" onSubmit={submit}>
      {expanded && (
        <span className="caption" aria-hidden="true">
          Long URL
        </span>
      )}
      <div className="shortener-row">
        <label className="field">
          <Link2 />
          <input
            aria-label="Long URL"
            required
            type="url"
            maxLength={4096}
            placeholder="Paste a long URL"
            value={url}
            onChange={(e) => setUrl(e.target.value)}
          />
          {url ? (
            <button
              type="button"
              aria-label="Clear URL"
              title="Clear URL"
              onClick={() => setUrl("")}
            >
              <X />
            </button>
          ) : (
            <button
              type="button"
              aria-label="Paste from clipboard"
              title="Paste"
              onClick={paste}
            >
              <Clipboard />
            </button>
          )}
        </label>
        <button disabled={!ready || busy} className="primary">
          {busy ? "Shortening…" : "Shorten link"} <ArrowRight />
        </button>
      </div>
      {expanded ? (
        <span className="caption" aria-hidden="true">
          Custom alias <i>(optional)</i>
        </span>
      ) : (
        <button
          className="toggle"
          type="button"
          aria-expanded={alias}
          onClick={() => setAlias(!alias)}
        >
          <PenLine />
          Custom alias <ChevronDown className={alias ? "rotate-180" : ""} />
        </button>
      )}
      {(expanded || alias) && (
        <label className="field alias-field">
          <span>{location.host}/s/</span>
          <input
            aria-label="Custom alias"
            name="alias"
            placeholder="your-name"
            pattern="[a-zA-Z0-9_\-]{3,40}"
            required={!expanded}
            title="3 to 40 letters, numbers, underscores or hyphens"
          />
        </label>
      )}
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
