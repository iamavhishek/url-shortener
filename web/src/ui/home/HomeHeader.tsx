import { Link2 } from "lucide-react";
import { authPaths } from "../../state/route.ts";
import PageLink from "../PageLink.tsx";

export default function HomeHeader() {
  return (
    <header className="home-bar">
      <div className="wordmark">
        <span>
          <Link2 />
        </span>
        Snip
      </div>
      <nav className="home-nav" aria-label="Page sections">
        <a href="#features">Features</a>
        <a href="#reports">Reports</a>
        <a href="#privacy">Privacy</a>
        <a href="#questions">Questions</a>
      </nav>
      <div className="home-auth">
        <PageLink href={authPaths.login} variant="ghost">
          Log in
        </PageLink>
        <PageLink href={authPaths.register} variant="secondary">
          Sign up
        </PageLink>
      </div>
    </header>
  );
}
