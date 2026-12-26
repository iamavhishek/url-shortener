import { create } from "zustand";
import type { Link } from "../types.ts";

type Store = {
  accessToken: string | null;
  email: string | null;
  links: Link[];
  ready: boolean;
};

// Only the browser manages the refresh cookie. The JWT lives in memory.
export const useStore = create<Store>(() => ({
  accessToken: null,
  email: null,
  links: [],
  ready: false,
}));
