import { useEffect, useRef, useState } from "react";
import type { FormEvent } from "react";
import { X } from "lucide-react";
import { authenticate } from "../state/session.ts";
import { errorMessage } from "../state/errors.ts";
import type { AuthMode } from "../types.ts";

type AuthDialogProps = {
  mode: AuthMode;
  change: (mode: AuthMode) => void;
  close: () => void;
  onSuccess: () => void;
};

export default function AuthDialog({
  mode,
  change,
  close,
  onSuccess,
}: AuthDialogProps) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const login = mode === "login";
  const title = login ? "Log in" : "Create account";
  useEffect(() => {
    const element = dialog.current;
    if (!element) return;
    element.showModal();
    element.querySelector("input")?.focus();
  }, []);
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    const data = new FormData(e.currentTarget);
    try {
      await authenticate(mode, {
        email: String(data.get("email")),
        password: String(data.get("password")),
      });
      onSuccess();
    } catch (err: unknown) {
      setError(errorMessage(err));
      setBusy(false);
    }
  }
  return (
    <dialog ref={dialog} aria-labelledby="title" onCancel={close}>
      <div className="dialog-head">
        <h2 id="title" className="dialog-title">
          {title}
        </h2>
        <button
          aria-label="Close"
          title="Close"
          className="row-action"
          type="button"
          onClick={close}
        >
          <X />
        </button>
      </div>
      <p className="dialog-sub">Save new links and track their clicks.</p>
      <form className="auth-form" onSubmit={submit}>
        <label className="form-label">
          Email
          <input
            className="field"
            name="email"
            type="email"
            required
            autoComplete="email"
          />
        </label>
        <label className="form-label">
          Password
          <input
            className="field"
            name="password"
            type="password"
            autoComplete={login ? "current-password" : "new-password"}
            required
            minLength={8}
            placeholder="At least 8 characters"
          />
        </label>
        {error && <p role="alert">{error}</p>}
        <button className="primary" disabled={busy}>
          {busy ? "Please wait…" : title}
        </button>
      </form>
      <button
        className="switch-auth"
        type="button"
        onClick={() => change(login ? "register" : "login")}
      >
        {login ? "New to Snip? Sign up" : "Already registered? Log in"}
      </button>
    </dialog>
  );
}
