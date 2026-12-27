import { publicPaths } from "../state/route.ts";
import PageLink from "./PageLink.tsx";

export default function PublicFooter() {
  return (
    <footer className="home-foot">
      <span>Snip</span>
      <nav aria-label="Footer">
        <PageLink href={publicPaths.privacy}>Privacy policy</PageLink>
        <PageLink href={publicPaths.report}>Report a link</PageLink>
      </nav>
    </footer>
  );
}
