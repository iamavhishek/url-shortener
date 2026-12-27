import type { Access, KeyKind } from "../types.ts";
import { useStore } from "./store.ts";
import { currentSession, withSession } from "./session.ts";
import { fetchKeys, createKey, deleteKey } from "../repo/keyRepo.ts";

export async function loadKeys(): Promise<void> {
  const started = currentSession();
  const keys = await withSession((token) => fetchKeys(token));
  if (started !== currentSession()) return;
  useStore.setState({ keys });
}

export async function addKey(
  kind: KeyKind,
  name: string,
  access: Access,
): Promise<string | null> {
  const started = currentSession();
  const item = await withSession((token) => createKey(kind, name, access, token));
  if (started !== currentSession()) return null;
  const { key, ...record } = item;
  useStore.setState((state) => ({
    keys: [record, ...(state.keys ?? [])],
  }));
  return key;
}

export async function removeKey(id: number): Promise<void> {
  const started = currentSession();
  await withSession((token) => deleteKey(id, token));
  if (started !== currentSession()) return;
  useStore.setState((state) => ({
    keys: state.keys?.filter((item) => item.id !== id) ?? null,
  }));
}
