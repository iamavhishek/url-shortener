import { defineConfig } from "vite";
import react, { reactCompilerPreset } from "@vitejs/plugin-react";
import babel from "@rolldown/plugin-babel";
import tailwindcss from "@tailwindcss/vite";

const api = "http://127.0.0.1:8080";

export default defineConfig({
  plugins: [
    react(),
    babel({ presets: [reactCompilerPreset()] }),
    tailwindcss(),
  ],
  server: {
    proxy: {
      "/api/": api,
      "/mcp": api,
      "/s/": api,
      // Short links are at the root, so everything that isn't a page of the
      // app or one of Vite's own files goes to Go.
      "^/(?!(?:dashboard|login|signup|forgot|reset|report|privacy|src)(?:[/?]|$))[A-Za-z0-9_-]{3,40}(?:\\?|$)":
        api,
    },
  },
});
