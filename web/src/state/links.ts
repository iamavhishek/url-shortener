import { useStore } from "./store.ts";
import { currentSession, withSession } from "./session.ts";
import { nextVisit, withNewLink } from "./visit.ts";
import { fetchLinks, createLink, deleteLink } from "../repo/linkRepo.ts";
import { readVisit, saveVisit } from "../repo/visitRepo.ts";
import type { Link, NewLink } from "../types.ts";

export async function loadLinks(): Promise<void> {
  const started = currentSession();
  const links = await withSession((token) => fetchLinks(token));
  if (started !== currentSession()) return;
  if (!useStore.getState().email) {
    useStore.setState({ links });
    return;
  }
  const { record, news } = nextVisit(readVisit(), links, Date.now());
  saveVisit(record);
  useStore.setState({ links, news });
}

/** Returns the new link, or null when the session changed meanwhile. */
export async function shorten(body: NewLink): Promise<Link | null> {
  const started = currentSession();
  const item = await withSession((token) => createLink(body, token));
  if (started !== currentSession()) return null;
  useStore.setState((state) => ({
    links: [item, ...state.links.filter((old) => old.code !== item.code)],
  }));
  const stored = useStore.getState().email ? readVisit() : null;
  if (stored) saveVisit(withNewLink(stored, item.code));
  return item;
}

export async function remove(code: string): Promise<void> {
  const started = currentSession();
  await withSession((token) => deleteLink(code, token));
  if (started !== currentSession()) return;
  useStore.setState((state) => ({
    links: state.links.filter((item) => item.code !== code),
  }));
}
