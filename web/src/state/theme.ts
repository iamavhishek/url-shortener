import { create } from "zustand";
import { readTheme, saveTheme } from "../repo/themeRepo.ts";
import type { Theme } from "../types.ts";

const useThemeStore = create<{ theme: Theme }>(() => ({ theme: readTheme() }));
const system = window.matchMedia("(prefers-color-scheme: dark)");

/** Tells the styles which colors to use. index.html does this first. */
function apply(): void {
  const { theme } = useThemeStore.getState();
  const dark = theme === "system" ? system.matches : theme === "dark";
  document.documentElement.dataset.theme = dark ? "dark" : "light";
}

apply();
system.addEventListener("change", apply);
// Another tab changed it.
window.addEventListener("storage", () => {
  useThemeStore.setState({ theme: readTheme() });
  apply();
});

export function useTheme(): Theme {
  return useThemeStore((state) => state.theme);
}

export function setTheme(theme: Theme): void {
  saveTheme(theme);
  useThemeStore.setState({ theme });
  apply();
}
