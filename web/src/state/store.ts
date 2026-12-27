import { create } from "zustand";
import type { Account, ApiKey, Link, News } from "../types.ts";

type Store = Omit<Account, "email"> & {
  accessToken: string | null;
  email: string | null;
  links: Link[];
  keys: ApiKey[] | null;
  news: News | null;
  ready: boolean;
};

/** Nobody signed in, and nothing of the last person left behind. */
export const signedOut: Omit<Store, "ready"> = {
  accessToken: null,
  id: 0,
  email: null,
  firstName: "",
  lastName: "",
  phone: "",
  apiEnabled: true,
  mcpEnabled: true,
  links: [],
  keys: null,
  news: null,
};

// Only the browser manages the refresh cookie. The JWT lives in memory.
export const useStore = create<Store>(() => ({ ...signedOut, ready: false }));
