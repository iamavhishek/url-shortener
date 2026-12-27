import type { ReactNode } from "react";
import { Link2 } from "lucide-react";
import { useStore } from "../state/store.ts";
import { authPaths, routePath } from "../state/route.ts";
import PageLink from "./PageLink.tsx";

type PublicHeaderProps = {
  /** Links to parts of the page. */
  children?: ReactNode;
  /** Off where the page itself is about logging in. */
  account?: boolean;
};

/** The bar above every page outside the dashboard. */
export default function PublicHeader({
  children,
  account = true,
}: PublicHeaderProps) {
  const signedIn = !!useStore((s) => s.email);
  return (
    <header className="home-bar">
      <PageLink href="/" className="wordmark">
        <span>
          <Link2 aria-hidden="true" />
        </span>
        Snip
      </PageLink>
      {children}
      {account && (
        <div className="home-auth">
          {signedIn ? (
            <PageLink
              href={routePath({ tab: "Home", link: "" })}
              variant="secondary"
            >
              Open dashboard
            </PageLink>
          ) : (
            <>
              <PageLink href={authPaths.login} variant="ghost">
                Log in
              </PageLink>
              <PageLink href={authPaths.register} variant="secondary">
                Sign up
              </PageLink>
            </>
          )}
        </div>
      )}
    </header>
  );
}
