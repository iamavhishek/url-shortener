import { useStore } from "./store.ts";
import { currentSession, withSession } from "./session.ts";
import { putAccess, putPassword, putProfile } from "../repo/accountRepo.ts";
import type { Account, Profile } from "../types.ts";

async function save(
  call: (token: string | null) => Promise<Account>,
): Promise<void> {
  const started = currentSession();
  const account = await withSession(call);
  if (started === currentSession()) useStore.setState(account);
}

export function saveProfile(
  form: Profile & { password: string },
): Promise<void> {
  return save((token) => putProfile(form, token));
}

/** Turns the API or the MCP server on or off for the whole account. */
export function setAccess(form: {
  api?: boolean;
  mcp?: boolean;
}): Promise<void> {
  return save((token) => putAccess(form, token));
}

/** Signs out every other browser and device. */
export function changePassword(
  current: string,
  password: string,
): Promise<void> {
  return withSession((token) => putPassword({ current, password }, token));
}
