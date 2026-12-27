import { request } from "./http.ts";
import type { Access, ApiKey, KeyKind, NewApiKey } from "../types.ts";

export function fetchKeys(token: string | null): Promise<ApiKey[]> {
  return request<ApiKey[]>("keys", "GET", undefined, token);
}

export function createKey(
  kind: KeyKind,
  name: string,
  access: Access,
  token: string | null,
): Promise<NewApiKey> {
  return request<NewApiKey>("keys", "POST", { kind, name, access }, token);
}

export function deleteKey(id: number, token: string | null): Promise<void> {
  return request<void>("keys/" + id, "DELETE", undefined, token);
}
