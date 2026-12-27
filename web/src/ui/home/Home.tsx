import { useStore } from "../../state/store.ts";
import { authPaths } from "../../state/route.ts";
import Shortener from "../Shortener.tsx";
import LinkRow from "../LinkRow.tsx";
import PageLink from "../PageLink.tsx";
import HomeHeader from "./HomeHeader.tsx";
import ExampleReport from "./ExampleReport.tsx";
import Features from "./Features.tsx";
import Questions from "./Questions.tsx";
import "../styles/home.css";

type HomeProps = {
  error: string;
};

export default function Home({ error }: HomeProps) {
  const links = useStore((s) => s.links);
  return (
    <div className="home">
      <HomeHeader />
      <main className="home-sheet">
        <section className="home-hero">
          <div className="hero-grid">
            <div className="hero-copy">
              <h1>Short links that are easy to share</h1>
              <p className="home-lede">
                Paste a long web address and get a short one. It’s free, and you
                don’t need an account.
              </p>
              <div className="hero-actions">
                <PageLink
                  href={authPaths.register}
                  variant="secondary"
                  size="lg"
                >
                  Create a free account
                </PageLink>
                <a href="#reports">See an example report</a>
              </div>
            </div>
            <div className="home-tool">
              <h2>Shorten a link</h2>
              <Shortener />
              {error && <p role="alert">{error}</p>}
            </div>
            {links.length > 0 && (
              <section className="guest-results" aria-labelledby="your-links">
                <div className="guest-head">
                  <h2 id="your-links">Your short links</h2>
                  <p>
                    Guest history clears on reload, so copy your links first.
                  </p>
                </div>
                <ul>
                  {links.map((item) => (
                    <LinkRow key={item.code} item={item} />
                  ))}
                </ul>
              </section>
            )}
          </div>
        </section>
        <Features />
        <section id="reports">
          <div className="section-head">
            <h2>See what happens after you share</h2>
            <p>
              Every link you save to a free account gets its own report. Move
              along the chart to read any day.
            </p>
          </div>
          <ExampleReport />
        </section>
        <Questions />
        <section className="home-join">
          <div>
            <h2>Keep your links and see their clicks</h2>
            <p>A free account takes about a minute.</p>
          </div>
          <PageLink href={authPaths.register} variant="primary" size="lg">
            Create a free account
          </PageLink>
        </section>
      </main>
      <footer className="home-foot">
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
