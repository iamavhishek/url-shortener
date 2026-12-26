import { request } from "./http.ts";
import type { Link, NewLink } from "../types.ts";

export function fetchLinks(token: string | null): Promise<Link[]> {
  return request<Link[]>("links", "GET", undefined, token);
}

export function createLink(body: NewLink, token: string | null): Promise<Link> {
  return request<Link>("links", "POST", body, token);
}

export function deleteLink(code: string, token: string | null): Promise<void> {
  return request<void>("links/" + code, "DELETE", undefined, token);
}
