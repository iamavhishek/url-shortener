import { request } from "./http.ts";
import type { AuthMode, Credentials, Session } from "../types.ts";

export function refreshSession(): Promise<Session> {
  return request<Session>("refresh", "POST");
}

export function signIn(
  mode: AuthMode,
  credentials: Credentials,
): Promise<Session> {
  return request<Session>(mode, "POST", credentials);
}

export function signOut(): Promise<void> {
  return request<void>("logout", "POST");
}
