import { useEffect, useRef } from "react";
import type { ReactNode } from "react";
import PublicHeader from "./PublicHeader.tsx";
import FeatureSlider from "./FeatureSlider.tsx";
import "./styles/shared.css";
import "./styles/home.css";
import "./styles/auth.css";

type AuthLayoutProps = {
  title: string;
  /** Shown in the browser tab. */
  tab: string;
  text: ReactNode;
  children: ReactNode;
};

/** One form beside what an account offers. */
export default function AuthLayout({
  title,
  tab,
  text,
  children,
}: AuthLayoutProps) {
  const main = useRef<HTMLDivElement>(null);
  useEffect(() => {
    // On a phone this would open the keyboard over the page.
    if (window.matchMedia("(pointer: fine)").matches)
      main.current?.querySelector("input")?.focus({ preventScroll: true });
    const before = document.title;
    document.title = `${tab} · Snip`;
    return () => {
      document.title = before;
    };
  }, [tab]);
  return (
    <div className="home auth">
      <PublicHeader account={false} />
      <main className="home-sheet auth-sheet">
        <div className="auth-main" ref={main}>
          <h1>{title}</h1>
          <p className="auth-sub">{text}</p>
          {children}
        </div>
        <aside className="auth-aside">
          <FeatureSlider />
        </aside>
      </main>
    </div>
  );
}
