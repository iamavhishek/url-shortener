import { request } from "./http.ts";
import type { Credentials, Session, SignUp } from "../types.ts";

export function refreshSession(): Promise<Session> {
  return request<Session>("refresh", "POST");
}

/** Creates an account when the form has a name, and logs in otherwise. */
export function signIn(form: Credentials | SignUp): Promise<Session> {
  return request<Session>(
    "firstName" in form ? "register" : "login",
    "POST",
    form,
  );
}

export function signOut(): Promise<void> {
  return request<void>("logout", "POST");
}

/** Answers the same whether or not the email has an account. */
export function requestReset(email: string): Promise<void> {
  return request<void>("password/forgot", "POST", { email });
}

export function resetPassword(token: string, password: string): Promise<void> {
  return request<void>("password/reset", "POST", { token, password });
}
