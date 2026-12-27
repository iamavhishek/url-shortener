import { useState } from "react";
import type { FormEvent } from "react";
import { sendResetLink } from "../state/recovery.ts";
import { errorMessage } from "../state/errors.ts";
import { authPaths } from "../state/route.ts";
import Button from "./kit/Button.tsx";
import TextField from "./kit/TextField.tsx";
import AuthLayout from "./AuthLayout.tsx";
import PageLink from "./PageLink.tsx";

export default function ForgotPage() {
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      await sendResetLink(email.trim());
      setSent(true);
    } catch (err: unknown) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }
  if (sent)
    return (
      <AuthLayout
        key="sent"
        title="Check your email"
        tab="Forgot password"
        text={
          <span role="status">
            If <b>{email.trim()}</b> has an account, a link to choose a new
            password is on its way. It works for one hour.
          </span>
        }
      >
        <div className="auth-form">
          <PageLink href={authPaths.login} variant="primary" size="lg">
            Back to log in
          </PageLink>
        </div>
        <p className="auth-switch">
          Nothing there? Look in your spam folder, or{" "}
          <Button variant="link" onClick={() => setSent(false)}>
            try again
          </Button>
          .
        </p>
      </AuthLayout>
    );
  return (
    <AuthLayout
      key="form"
      title="Forgot your password?"
      tab="Forgot password"
      text="Enter your email and we’ll send you a link to choose a new one."
    >
      <form className="auth-form" onSubmit={submit}>
        <TextField
          label="Email"
          size="lg"
          name="email"
          type="email"
          placeholder="you@example.com"
          autoComplete="email"
          required
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        {error && <p role="alert">{error}</p>}
        <Button type="submit" variant="primary" size="lg" disabled={busy}>
          {busy ? "Please wait…" : "Send link"}
        </Button>
      </form>
      <p className="auth-switch">
        Remembered it? <PageLink href={authPaths.login}>Log in</PageLink>
      </p>
    </AuthLayout>
  );
}
