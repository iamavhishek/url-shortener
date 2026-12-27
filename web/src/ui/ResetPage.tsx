import { useState } from "react";
import type { FormEvent } from "react";
import { chooseNewPassword, resetToken } from "../state/recovery.ts";
import { errorMessage } from "../state/errors.ts";
import { authPaths, publicPaths } from "../state/route.ts";
import Button from "./kit/Button.tsx";
import PasswordField from "./kit/PasswordField.tsx";
import AuthLayout from "./AuthLayout.tsx";
import PageLink from "./PageLink.tsx";

/** Opened from the link in the email. */
export default function ResetPage() {
  const [token] = useState(() => resetToken(window.location.hash));
  const [done, setDone] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const password = String(new FormData(e.currentTarget).get("password"));
    setBusy(true);
    setError("");
    try {
      await chooseNewPassword(token, password);
      setDone(true);
    } catch (err: unknown) {
      setError(errorMessage(err));
    } finally {
      setBusy(false);
    }
  }
  if (done)
    return (
      <AuthLayout
        key="done"
        title="Password changed"
        tab="New password"
        text={
          <span role="status">
            You’re logged out everywhere. Log in with your new password.
          </span>
        }
      >
        <div className="auth-form">
          <PageLink href={authPaths.login} variant="primary" size="lg">
            Log in
          </PageLink>
        </div>
      </AuthLayout>
    );
  if (!token)
    return (
      <AuthLayout
        key="incomplete"
        title="This link is incomplete"
        tab="New password"
        text="Open the link from the email again, or ask for a new one."
      >
        <div className="auth-form">
          <PageLink href={publicPaths.forgot} variant="primary" size="lg">
            Get a new link
          </PageLink>
        </div>
      </AuthLayout>
    );
  return (
    <AuthLayout
      key="form"
      title="Choose a new password"
      tab="New password"
      text="This logs you out on every browser and device."
    >
      <form className="auth-form" onSubmit={submit}>
        <PasswordField
          label="New password"
          hint="At least 8 characters"
          size="lg"
          name="password"
          placeholder="Choose a password"
          autoComplete="new-password"
        />
        {error && <p role="alert">{error}</p>}
        <Button type="submit" variant="primary" size="lg" disabled={busy}>
          {busy ? "Please wait…" : "Save password"}
        </Button>
      </form>
      <p className="auth-switch">
        Link too old?{" "}
        <PageLink href={publicPaths.forgot}>Get a new one</PageLink>
      </p>
    </AuthLayout>
  );
}
