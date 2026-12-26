import type { MouseEvent } from "react";
import { useStore } from "../../state/store.ts";
import type { AuthMode } from "../../types.ts";
import Shortener from "../Shortener.tsx";
import LinkRow from "../LinkRow.tsx";
import HomeHeader from "./HomeHeader.tsx";
import ExampleReport from "./ExampleReport.tsx";
import Features from "./Features.tsx";
import Questions from "./Questions.tsx";
import "../styles/home.css";

type HomeProps = {
  error: string;
  openAuth: (event: MouseEvent<HTMLButtonElement>, mode: AuthMode) => void;
};

export default function Home({ error, openAuth }: HomeProps) {
  const links = useStore((s) => s.links);
  return (
    <div className="home">
      <HomeHeader openAuth={openAuth} />
      <main>
        <section className="home-hero">
          <div className="home-wrap hero-grid">
            <div className="hero-copy">
              <h1>Short links that are easy to share</h1>
              <p className="home-lede">
                Paste a long web address and get a short one. It’s free, and you
                don’t need an account.
              </p>
              <div className="hero-actions">
                <button
                  className="primary"
                  onClick={(e) => openAuth(e, "register")}
                >
                  Create a free account
                </button>
                <a href="#reports">See an example report</a>
              </div>
            </div>
            <div className="home-tool">
              <h2>Shorten a link</h2>
              <Shortener expanded />
              {error && <p role="alert">{error}</p>}
            </div>
            <section className="guest-results" aria-labelledby="your-links">
              <div className="guest-head">
                <h2 id="your-links">Your short links</h2>
                <p>
                  {links.length
                    ? "Guest history clears on reload, so copy your links first."
                    : "Links you shorten appear here, ready to copy."}
                </p>
              </div>
              {links.length > 0 && (
                <ul>
                  {links.map((item) => (
                    <LinkRow key={item.code} item={item} />
                  ))}
                </ul>
              )}
            </section>
          </div>
        </section>
        <Features />
        <section id="reports" className="home-reports">
          <div className="home-wrap home-section">
            <div className="section-head">
              <h2>See what happens after you share</h2>
              <p>
                Every link you save to a free account gets its own report. Move
                along the chart to read any day.
              </p>
            </div>
            <ExampleReport />
          </div>
        </section>
        <Questions />
        <section className="home-wrap">
          <div className="home-join">
            <div>
              <h2>Keep your links and see their clicks</h2>
              <p>
                Create a free account with an email address and a password.
              </p>
            </div>
            <button onClick={(e) => openAuth(e, "register")}>
              Create a free account
            </button>
          </div>
        </section>
      </main>
      <footer className="home-wrap home-foot">
        <span>Snip</span>
        <nav aria-label="Footer">
          <a href="#features">Features</a>
          <a href="#reports">Reports</a>
          <a href="#privacy">Privacy</a>
          <a href="#questions">Questions</a>
        </nav>
      </footer>
    </div>
  );
}
