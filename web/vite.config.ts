import { defineConfig } from "vite";
import react, { reactCompilerPreset } from "@vitejs/plugin-react";
import babel from "@rolldown/plugin-babel";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  plugins: [
    react(),
    babel({ presets: [reactCompilerPreset()] }),
    tailwindcss(),
  ],
  server: {
    proxy: { "/api/": "http://127.0.0.1:8080", "/s/": "http://127.0.0.1:8080", "/mcp": "http://127.0.0.1:8080" },
  },
});
