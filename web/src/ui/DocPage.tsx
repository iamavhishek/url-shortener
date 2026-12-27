import { useEffect } from "react";
import type { ReactNode } from "react";
import PublicFooter from "./PublicFooter.tsx";
import PublicHeader from "./PublicHeader.tsx";
import "./styles/shared.css";
import "./styles/home.css";
import "./styles/doc.css";

type DocPageProps = {
  title: string;
  /** Shown in the browser tab. */
  tab: string;
  text: ReactNode;
  children: ReactNode;
};

/** A page to read or fill in, with its title beside it. */
export default function DocPage({ title, tab, text, children }: DocPageProps) {
  useEffect(() => {
    const before = document.title;
    document.title = `${tab} · Snip`;
    return () => {
      document.title = before;
    };
  }, [tab]);
  return (
    <div className="home doc">
      <PublicHeader />
      <main className="home-sheet doc-sheet">
        <div className="doc-head">
          <h1>{title}</h1>
          <p>{text}</p>
        </div>
        <div className="doc-body">{children}</div>
      </main>
      <PublicFooter />
    </div>
  );
}
