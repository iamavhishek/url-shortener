import { useEffect, useRef, useState } from "react";
import type { MouseEvent } from "react";
import { useStore } from "../state/store.ts";
import { restore } from "../state/startup.ts";
import { loadLinks } from "../state/links.ts";
import { logout } from "../state/session.ts";
import { errorMessage } from "../state/errors.ts";
import type { AuthMode } from "../types.ts";
import AuthDialog from "./AuthDialog.tsx";
import Dashboard from "./Dashboard.tsx";
import Home from "./home/Home.tsx";

export default function App() {
  const { email, ready } = useStore();
  const [mode, setMode] = useState<AuthMode | "">("");
  const opener = useRef<HTMLButtonElement | null>(null);
  function openAuth(event: MouseEvent<HTMLButtonElement>, nextMode: AuthMode) {
    opener.current = event.currentTarget;
    setMode(nextMode);
  }
  function closeAuth() {
    setMode("");
    requestAnimationFrame(() => opener.current?.focus());
  }
  const [error, setError] = useState("");
  async function run(action: () => Promise<void>) {
    setError("");
    try {
      await action();
    } catch (e: unknown) {
      setError(errorMessage(e));
    }
  }
  useEffect(() => {
    run(restore);
  }, []);
  if (!ready)
    return (
      <div className="boot" role="status">
        Loading Snip…
      </div>
    );
  return (
    <>
      {email ? (
        <Dashboard key={email} error={error} run={run} logout={logout} />
      ) : (
        <Home error={error} openAuth={openAuth} />
      )}
      {mode && (
        <AuthDialog
          key={mode}
          mode={mode}
          change={setMode}
          close={closeAuth}
          onSuccess={() => {
            setMode("");
            run(loadLinks);
          }}
        />
      )}
    </>
  );
}
