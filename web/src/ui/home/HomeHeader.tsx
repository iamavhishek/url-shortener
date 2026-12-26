import { Link2 } from "lucide-react";
import type { MouseEvent } from "react";
import type { AuthMode } from "../../types.ts";

type HomeHeaderProps = {
  openAuth: (event: MouseEvent<HTMLButtonElement>, mode: AuthMode) => void;
};

export default function HomeHeader({ openAuth }: HomeHeaderProps) {
  return (
    <header className="home-wrap home-bar">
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
        <button className="home-login" onClick={(e) => openAuth(e, "login")}>
          Log in
        </button>
        <button className="home-signup" onClick={(e) => openAuth(e, "register")}>
          Sign up
        </button>
      </div>
    </header>
  );
}
