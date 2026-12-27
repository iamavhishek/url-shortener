import type { ComponentProps, MouseEvent } from "react";
import { navigate } from "../state/route.ts";

type PageLinkProps = ComponentProps<"a"> & {
  href: string;
  /** Looks like a button. Leave out for a plain link. */
  variant?: "primary" | "secondary" | "ghost";
  size?: "md" | "lg";
};

/** A link to another page of the app, opened without a reload. */
export default function PageLink({
  href,
  variant,
  size = "md",
  className = "",
  ...rest
}: PageLinkProps) {
  function open(event: MouseEvent) {
    // Let the browser open new tabs and windows.
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)
      return;
    event.preventDefault();
    navigate(href);
    window.scrollTo({ top: 0, behavior: "instant" });
  }
  const look = variant ? ["button", variant, size] : [];
  return (
    <a
      href={href}
      className={[...look, className].filter(Boolean).join(" ") || undefined}
      onClick={open}
      {...rest}
    />
  );
}
