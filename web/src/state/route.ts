import { useSyncExternalStore } from "react";
import type { AuthMode, PublicPage } from "../types.ts";

export const tabs = ["Home", "Links", "Activity", "API", "MCP", "Settings"] as const;
export type Tab = (typeof tabs)[number];
/** Links with a link is that link's own analytics page. */
export type Route = { tab: Tab; link: string };

const paths: Record<Tab, string> = {
  Home: "/dashboard",
  Links: "/dashboard/links",
  Activity: "/dashboard/activity",
  API: "/dashboard/api",
  MCP: "/dashboard/mcp",
  Settings: "/dashboard/settings",
};

const linkPattern = /^[A-Za-z0-9_-]{3,40}$/;
const home: Route = { tab: "Home", link: "" };

export function parseRoute(pathname: string, search: string): Route | null {
  const path =
    pathname.length > 1 && pathname.endsWith("/")
      ? pathname.slice(0, -1)
      : pathname;
  const query = new URLSearchParams(search).get("link") ?? "";
  const link = linkPattern.test(query) ? query : "";
  const tab = tabs.find((tab) => paths[tab] === path);
  if (tab) return { tab, link: tab === "Activity" ? link : "" };
  // Analytics used to be a page of its own; its old addresses still work.
  if (path === "/dashboard/analytics")
    return link ? { tab: "Links", link } : home;
  const code = path.startsWith(paths.Links + "/")
    ? path.slice(paths.Links.length + 1)
    : "";
  if (linkPattern.test(code)) return { tab: "Links", link: code };
  return path.startsWith("/dashboard/") ? home : null;
}

export function routePath({ tab, link }: Route): string {
  if (link && tab === "Links") return `${paths.Links}/${link}`;
  if (link && tab === "Activity") return `${paths.Activity}?link=${link}`;
  return paths[tab];
}

export const authPaths: Record<AuthMode, string> = {
  login: "/login",
  register: "/signup",
};

export function parseAuth(pathname: string): AuthMode | null {
  if (pathname === authPaths.login) return "login";
  return pathname === authPaths.register ? "register" : null;
}

export const publicPaths: Record<PublicPage, string> = {
  forgot: "/forgot",
  reset: "/reset",
  report: "/report",
  privacy: "/privacy",
};

export function parsePublic(pathname: string): PublicPage | null {
  const pages = Object.keys(publicPaths) as PublicPage[];
  return pages.find((page) => publicPaths[page] === pathname) ?? null;
}

const listeners = new Set<() => void>();

function subscribe(listener: () => void): () => void {
  listeners.add(listener);
  window.addEventListener("popstate", listener);
  return () => {
    listeners.delete(listener);
    window.removeEventListener("popstate", listener);
  };
}

function snapshot(): string {
  return window.location.pathname + window.location.search;
}

function splitPath(value: string): [string, string] {
  const index = value.indexOf("?");
  return index === -1
    ? [value, ""]
    : [value.slice(0, index), value.slice(index)];
}

export function navigate(path: string, replace = false): void {
  if (path === snapshot()) return;
  if (replace) window.history.replaceState(null, "", path);
  else window.history.pushState(null, "", path);
  for (const listener of [...listeners]) listener();
}

export function useRoute(): Route | null {
  const current = useSyncExternalStore(subscribe, snapshot);
  const [pathname, search] = splitPath(current);
  return parseRoute(pathname, search);
}

export function useAuthRoute(): AuthMode | null {
  return parseAuth(splitPath(useSyncExternalStore(subscribe, snapshot))[0]);
}

export function usePublicPage(): PublicPage | null {
  return parsePublic(splitPath(useSyncExternalStore(subscribe, snapshot))[0]);
}
