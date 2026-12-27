import type { Theme } from "../types.ts";

const key = "snip-theme";

export function readTheme(): Theme {
  try {
    const saved = globalThis.localStorage?.getItem(key);
    return saved === "light" || saved === "dark" ? saved : "system";
  } catch {
    return "system";
  }
}

export function saveTheme(theme: Theme): void {
  try {
    globalThis.localStorage?.setItem(key, theme);
  } catch {
    // Without storage, the choice lasts until the page closes.
  }
}
