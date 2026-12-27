import { request } from "./http.ts";
import type { Account, Profile } from "../types.ts";

/** A new email also needs the password. */
export function putProfile(
  form: Profile & { password: string },
  token: string | null,
): Promise<Account> {
  return request<Account>("account", "PUT", form, token);
}

export function putPassword(
  form: { current: string; password: string },
  token: string | null,
): Promise<void> {
  return request<void>("account/password", "PUT", form, token);
}

export function putAccess(
  form: { api?: boolean; mcp?: boolean },
  token: string | null,
): Promise<Account> {
  return request<Account>("account/access", "PUT", form, token);
}
