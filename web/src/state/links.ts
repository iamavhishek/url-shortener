import { useStore } from "./store.ts";
import { currentSession, withSession } from "./session.ts";
import { fetchLinks, createLink, deleteLink } from "../repo/linkRepo.ts";
import type { NewLink } from "../types.ts";

export async function loadLinks(): Promise<void> {
  const started = currentSession();
  const links = await withSession((token) => fetchLinks(token));
  if (started === currentSession()) useStore.setState({ links });
}

export async function shorten(body: NewLink): Promise<void> {
  const started = currentSession();
  const item = await withSession((token) => createLink(body, token));
  if (started !== currentSession()) return;
  useStore.setState((state) => ({
    links: [item, ...state.links.filter((old) => old.code !== item.code)],
  }));
}

export async function remove(code: string): Promise<void> {
  const started = currentSession();
  await withSession((token) => deleteLink(code, token));
  if (started !== currentSession()) return;
  useStore.setState((state) => ({
    links: state.links.filter((item) => item.code !== code),
  }));
}
