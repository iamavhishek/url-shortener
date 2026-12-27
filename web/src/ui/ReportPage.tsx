import { useState } from "react";
import type { FormEvent } from "react";
import { reportLink } from "../state/reports.ts";
import { errorMessage } from "../state/errors.ts";
import type { ReportReason } from "../types.ts";
import Button from "./kit/Button.tsx";
import Choices from "./kit/Choices.tsx";
import type { Choice } from "./kit/Choices.tsx";
import TextArea from "./kit/TextArea.tsx";
import TextField from "./kit/TextField.tsx";
import DocPage from "./DocPage.tsx";
import PageLink from "./PageLink.tsx";

const reasons: readonly Choice<ReportReason>[] = [
  {
    value: "phishing",
    label: "Phishing or a scam",
    text: "It pretends to be someone else, or asks for passwords or money.",
  },
  {
    value: "malware",
    label: "Malware",
    text: "It downloads or runs something harmful.",
  },
  { value: "spam", label: "Spam", text: "It was sent to you unasked." },
  {
    value: "illegal",
    label: "Illegal content",
    text: "What it opens breaks the law.",
  },
  { value: "other", label: "Something else", text: "Tell us below." },
];

export default function ReportPage() {
  const [link, setLink] = useState("");
  const [reason, setReason] = useState<ReportReason>("phishing");
  const [details, setDetails] = useState("");
  const [sent, setSent] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      await reportLink({ link, reason, details });
      setSent(true);
      window.scrollTo({ top: 0, behavior: "instant" });
    } catch (err: unknown) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }
  function another() {
    setLink("");
    setDetails("");
    setSent(false);
  }
  if (sent)
    return (
      <DocPage
        title="Thanks for telling us"
        tab="Report a link"
        text={
          <span role="status">
            We’ll look at the link. If it’s harmful, it stops working and opens
            a warning instead.
          </span>
        }
      >
        <div className="doc-actions">
          <PageLink href="/" variant="primary" size="lg">
            Go to Snip
          </PageLink>
          <Button size="lg" onClick={another}>
            Report another link
          </Button>
        </div>
      </DocPage>
    );
  return (
    <DocPage
      title="Report a link"
      tab="Report a link"
      text="Did a Snip link take you somewhere harmful? Tell us and we’ll look at it. You don’t need an account."
    >
      <form className="doc-form" onSubmit={submit}>
        <TextField
          label="Short link"
          size="lg"
          name="link"
          placeholder={location.host + "/abc123"}
          autoCapitalize="none"
          spellCheck={false}
          maxLength={4096}
          required
          value={link}
          onChange={(e) => setLink(e.target.value)}
        />
        <Choices
          label="What’s wrong with it?"
          value={reason}
          options={reasons}
          onChange={setReason}
        />
        <TextArea
          label={reason === "other" ? "Details" : "Details (optional)"}
          name="details"
          placeholder="Where you got the link, and what happened"
          maxLength={1000}
          required={reason === "other"}
          value={details}
          onChange={(e) => setDetails(e.target.value)}
        />
        {error && <p role="alert">{error}</p>}
        <Button type="submit" variant="primary" size="lg" disabled={busy}>
          {busy ? "Sending…" : "Send report"}
        </Button>
      </form>
    </DocPage>
  );
}
