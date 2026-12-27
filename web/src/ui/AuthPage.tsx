import { useEffect, useRef, useState } from "react";
import type { FormEvent } from "react";
import { Link2 } from "lucide-react";
import { authenticate } from "../state/session.ts";
import { errorMessage } from "../state/errors.ts";
import { authPaths } from "../state/route.ts";
import type { AuthMode } from "../types.ts";
import Button from "./kit/Button.tsx";
import TextField from "./kit/TextField.tsx";
import PageLink from "./PageLink.tsx";
import FeatureSlider from "./FeatureSlider.tsx";
import "./styles/shared.css";
import "./styles/home.css";
import "./styles/auth.css";

type AuthPageProps = {
  mode: AuthMode;
  /** Shown in place of a dashboard page that needs an account. */
  blocked: boolean;
  /** Why the visitor ended up here, such as an expired session. */
  notice: string;
  onSuccess: () => void;
};

export default function AuthPage({
  mode,
  blocked,
  notice,
  onSuccess,
}: AuthPageProps) {
  const form = useRef<HTMLFormElement>(null);
  const [failed, setFailed] = useState({ mode, text: notice });
  const [visible, setVisible] = useState(false);
  const [busy, setBusy] = useState(false);
  const login = mode === "login";
  const title = login ? "Log in" : "Create your account";
  // What went wrong on one page says nothing about the other.
  const error = failed.mode === mode ? failed.text : "";
  useEffect(() => {
    // On a phone this would open the keyboard over the page.
    if (window.matchMedia("(pointer: fine)").matches)
      form.current?.querySelector("input")?.focus({ preventScroll: true });
    const before = document.title;
    document.title = `${login ? "Log in" : "Sign up"} · Snip`;
    return () => {
      document.title = before;
    };
  }, [login]);
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBusy(true);
    setFailed({ mode, text: "" });
    const data = new FormData(e.currentTarget);
    const text = (name: string) => String(data.get(name) ?? "");
    const credentials = { email: text("email"), password: text("password") };
    try {
      await authenticate(
        login
          ? credentials
          : {
              ...credentials,
              firstName: text("firstName"),
              lastName: text("lastName"),
              phone: text("phone"),
            },
      );
      onSuccess();
    } catch (err: unknown) {
      setFailed({ mode, text: errorMessage(err) });
      setBusy(false);
    }
  }
  return (
    <div className="home auth">
      <header className="home-bar">
        <PageLink href="/" className="wordmark">
          <span>
            <Link2 aria-hidden="true" />
          </span>
          Snip
        </PageLink>
      </header>
      <main className="home-sheet auth-sheet">
        <div className="auth-main">
          <h1>{title}</h1>
          <p className="auth-sub">
            {blocked
              ? "Log in to open this page."
              : login
                ? "Your links and their clicks are waiting."
                : "Save your links and see who clicks them. It’s free."}
          </p>
          <form ref={form} className="auth-form" onSubmit={submit}>
            {!login && (
              <div className="auth-names">
                <TextField
                  label="First name"
                  size="lg"
                  name="firstName"
                  placeholder="Maya"
                  required
                  maxLength={60}
                  autoComplete="given-name"
                />
                <TextField
                  label="Last name"
                  size="lg"
                  name="lastName"
                  placeholder="Sharma"
                  required
                  maxLength={60}
                  autoComplete="family-name"
                />
              </div>
            )}
            {/* The keys keep what was typed when switching between the pages. */}
            <TextField
              key="email"
              label="Email"
              size="lg"
              name="email"
              placeholder="you@example.com"
              type="email"
              required
              autoComplete="email"
            />
            {!login && (
              <TextField
                label="Phone (optional)"
                size="lg"
                name="phone"
                placeholder="+1 555 010 0199"
                type="tel"
                maxLength={30}
                autoComplete="tel"
              />
            )}
            <TextField
              key="password"
              label="Password"
              hint={login ? undefined : "At least 8 characters"}
              size="lg"
              name="password"
              placeholder={login ? "Your password" : "Choose a password"}
              type={visible ? "text" : "password"}
              autoComplete={login ? "current-password" : "new-password"}
              required
              minLength={8}
              end={
                <button
                  type="button"
                  aria-pressed={visible}
                  onClick={() => setVisible(!visible)}
                >
                  {visible ? "Hide" : "Show"}
                </button>
              }
            />
            {error && <p role="alert">{error}</p>}
            <Button type="submit" variant="primary" size="lg" disabled={busy}>
              {busy ? "Please wait…" : login ? "Log in" : "Create account"}
            </Button>
          </form>
          <p className="auth-switch">
            {login ? "New to Snip?" : "Already have an account?"}{" "}
            <PageLink href={authPaths[login ? "register" : "login"]}>
              {login ? "Sign up" : "Log in"}
            </PageLink>
          </p>
        </div>
        <aside className="auth-aside">
          <FeatureSlider />
        </aside>
      </main>
    </div>
  );
}
