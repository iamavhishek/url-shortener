import { ApiError } from "../repo/http.ts";
import { useStore } from "./store.ts";
import { refresh } from "./session.ts";
import { loadLinks } from "./links.ts";

/** Loads the links right after signing in. */
export async function enter(): Promise<void> {
  try {
    await loadLinks();
  } finally {
    useStore.setState({ ready: true });
  }
}

export async function restore(): Promise<void> {
  try {
    await refresh();
    await loadLinks();
  } catch (error: unknown) {
    if (!(error instanceof ApiError) || error.status !== 401) throw error;
  } finally {
    useStore.setState({ ready: true });
  }
}
