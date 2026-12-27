import { useState } from "react";
import type { FormEvent } from "react";
import { ArrowRight, Clipboard, Link2, X } from "lucide-react";
import { useStore } from "../state/store.ts";
import { webAddress } from "../state/address.ts";
import { shorten } from "../state/links.ts";
import type { Link } from "../types.ts";
import { errorMessage } from "../state/errors.ts";
import Button from "./kit/Button.tsx";
import TextField from "./kit/TextField.tsx";

type ShortenerProps = {
  onCreated?: (link: Link) => void;
};

export default function Shortener({ onCreated }: ShortenerProps) {
  const [url, setUrl] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const ready = useStore((s) => s.ready);
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const address = webAddress(url);
    if (!address) {
      setError("Enter a web address, such as example.com/page.");
      return;
    }
    setBusy(true);
    setError("");
    try {
      const aliasValue = new FormData(form).get("alias");
      const link = await shorten({
        url: address,
        alias: typeof aliasValue === "string" ? aliasValue : "",
      });
      form.reset();
      setUrl("");
      if (link) onCreated?.(link);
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
      <span className="caption" aria-hidden="true">
        Long URL
      </span>
      <div className="shortener-row">
        <TextField
          size="lg"
          icon={Link2}
          aria-label="Long URL"
          required
          type="text"
          inputMode="url"
          autoCapitalize="none"
          spellCheck={false}
          maxLength={4096}
          placeholder="Paste a long URL"
          value={url}
          onChange={(e) => setUrl(e.target.value)}
          end={
            url ? (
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
            )
          }
        />
        <Button
          type="submit"
          variant="primary"
          size="lg"
          disabled={!ready || busy}
        >
          {busy ? "Shortening…" : "Shorten link"} <ArrowRight />
        </Button>
      </div>
      <span className="caption" aria-hidden="true">
        Custom alias <i>(optional)</i>
      </span>
      <TextField
        className="alias-field"
        size="lg"
        prefix={location.host + "/s/"}
        aria-label="Custom alias"
        name="alias"
        placeholder="your-name"
        pattern="[a-zA-Z0-9_\-]{3,40}"
        title="3 to 40 letters, numbers, underscores or hyphens"
      />
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
