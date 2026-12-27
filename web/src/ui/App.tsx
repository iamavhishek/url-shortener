import { useEffect, useState } from "react";
import { useStore } from "../state/store.ts";
import { enter, restore } from "../state/startup.ts";
import { logout } from "../state/session.ts";
import {
  navigate,
  useAuthRoute,
  usePublicPage,
  useRoute,
} from "../state/route.ts";
import { errorMessage } from "../state/errors.ts";
import AuthPage from "./AuthPage.tsx";
import Dashboard from "./Dashboard.tsx";
import ForgotPage from "./ForgotPage.tsx";
import PrivacyPage from "./PrivacyPage.tsx";
import ReportPage from "./ReportPage.tsx";
import ResetPage from "./ResetPage.tsx";
import Home from "./home/Home.tsx";
import { Boot } from "./Skeleton.tsx";

export default function App() {
  const { id, email, ready } = useStore();
  const auth = useAuthRoute();
  const page = usePublicPage();
  // The dashboard needs an account. Its address stays, so logging in, also
  // after a session expired, continues on the same page.
  const blocked = !!useRoute();
  const [error, setError] = useState("");
  async function run(action: () => Promise<void>) {
    setError("");
    try {
      await action();
    } catch (e: unknown) {
      setError(errorMessage(e));
    }
  }
  async function leave() {
    await logout();
    navigate("/", true);
  }
  useEffect(() => {
    run(restore);
  }, []);
  if (page === "forgot") return <ForgotPage />;
  if (page === "reset") return <ResetPage />;
  if (page === "report") return <ReportPage />;
  if (page === "privacy") return <PrivacyPage />;
  if (!ready) return <Boot signedIn={!!email} />;
  if (email)
    return <Dashboard key={id} error={error} run={run} logout={leave} />;
  if (auth || blocked)
    return (
      <AuthPage
        mode={auth ?? "login"}
        blocked={blocked}
        notice={error}
        onSuccess={() => run(enter)}
      />
    );
  return <Home error={error} />;
}
