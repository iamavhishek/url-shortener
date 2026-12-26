import { useStore } from "./store.ts";
import { refreshSession, signIn, signOut } from "../repo/authRepo.ts";
import { ApiError } from "../repo/http.ts";
import type { AuthMode, Credentials } from "../types.ts";

// A login or logout invalidates requests started by the previous session.
let sessionId = 0;
let refreshing: Promise<void> | null | undefined;

export function currentSession(): number {
  return sessionId;
}

export function refresh(): Promise<void> {
  const started = sessionId;
  // Parallel requests in this tab share one token rotation.
  refreshing ??= refreshSession()
    .then((session) => {
      if (started === sessionId) useStore.setState(session);
    })
    .catch((error: unknown) => {
      if (
        started === sessionId &&
        error instanceof ApiError &&
        error.status === 401
      ) {
        sessionId++;
        useStore.setState({ accessToken: null, email: null, links: [] });
      }
      throw error;
    })
    .finally(() => {
      refreshing = null;
    });
  return refreshing;
}

export async function withSession<T>(
  call: (token: string | null) => Promise<T>,
): Promise<T> {
  const started = sessionId;
  const { accessToken } = useStore.getState();
  try {
    return await call(accessToken);
  } catch (error: unknown) {
    if (
      !(error instanceof ApiError) ||
      error.status !== 401 ||
      !accessToken ||
      started !== sessionId
    )
      throw error;
    if (accessToken === useStore.getState().accessToken) await refresh();
    if (started !== sessionId) throw error;
    return call(useStore.getState().accessToken);
  }
}

export async function authenticate(
  mode: AuthMode,
  credentials: Credentials,
): Promise<void> {
  const session = await signIn(mode, credentials);
  sessionId++;
  useStore.setState({ ...session, links: [] });
}
export async function logout(): Promise<void> {
  // Let an in-flight cookie rotation finish before revoking the cookie.
  if (refreshing) await refreshing.catch(() => {});
  await signOut();
  sessionId++;
  useStore.setState({ accessToken: null, email: null, links: [] });
}
