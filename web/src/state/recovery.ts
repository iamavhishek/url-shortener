import { useStore } from "./store.ts";
import { logout } from "./session.ts";
import { requestReset, resetPassword } from "../repo/authRepo.ts";

export function sendResetLink(email: string): Promise<void> {
  return requestReset(email);
}

/** The token follows a #, which browsers never send to a server. */
export function resetToken(hash: string): string {
  return new URLSearchParams(hash.replace(/^#/, "")).get("token") ?? "";
}

/** Signs out every browser and device, including this one. */
export async function chooseNewPassword(
  token: string,
  password: string,
): Promise<void> {
  await resetPassword(token, password);
  // The server has already ended the session, so a failure changes nothing.
  if (useStore.getState().email) await logout().catch(() => {});
}
