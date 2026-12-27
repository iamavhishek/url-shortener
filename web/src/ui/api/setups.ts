/** How each app connects to Snip's MCP server, from the app's own docs. */
type Setup = {
  app: string;
  /** Where the code goes. */
  where: string;
  code: (url: string) => string;
};

const terminal = "Run this in a terminal.";
const bearer = "Authorization: Bearer YOUR_KEY";
const headers = { Authorization: "Bearer YOUR_KEY" };
const json = (value: object) => JSON.stringify(value, null, 2);
const servers = (snip: object) => json({ mcpServers: { snip } });

export const setups: readonly Setup[] = [
  {
    app: "Claude Code",
    where: terminal,
    code: (url) =>
      `claude mcp add --scope user --transport http snip ${url} \\\n  --header "${bearer}"`,
  },
  {
    app: "Codex",
    where: "Add this to ~/.codex/config.toml.",
    code: (url) =>
      `[mcp_servers.snip]\nurl = "${url}"\nhttp_headers = { Authorization = "Bearer YOUR_KEY" }`,
  },
  {
    app: "OpenCode",
    where: terminal,
    code: (url) =>
      `opencode mcp add snip --global \\\n  --url ${url} \\\n  --header "Authorization=Bearer YOUR_KEY"`,
  },
  {
    app: "Cursor",
    where: "Add this to ~/.cursor/mcp.json.",
    code: (url) => servers({ url, headers }),
  },
  {
    app: "VS Code",
    where: "Add this to ~/.copilot/mcp-config.json.",
    code: (url) => servers({ type: "http", url, headers, tools: ["*"] }),
  },
  {
    app: "Copilot CLI",
    where: terminal,
    code: (url) =>
      `copilot mcp add --transport http \\\n  --header "${bearer}" \\\n  snip ${url}`,
  },
  {
    app: "Gemini CLI",
    where: terminal,
    code: (url) =>
      `gemini mcp add --scope user --transport http \\\n  --header "${bearer}" \\\n  snip ${url}`,
  },
  {
    app: "Antigravity",
    where: "Add this to ~/.gemini/config/mcp_config.json.",
    code: (url) => servers({ serverUrl: url, headers }),
  },
  {
    app: "Zed",
    where: "Add this to your Zed settings file.",
    code: (url) => json({ context_servers: { snip: { url, headers } } }),
  },
  {
    app: "Devin (Windsurf)",
    where: "Add this to ~/.config/devin/mcp_config.json.",
    code: (url) => servers({ url, headers }),
  },
  {
    app: "Cline",
    where: "In Cline, open MCP Servers, Configure, and add this.",
    code: (url) => servers({ type: "streamableHttp", url, headers }),
  },
  {
    app: "Kiro",
    where: "Add this to ~/.kiro/settings/mcp.json.",
    code: (url) => servers({ url, headers }),
  },
  {
    app: "Factory Droid",
    where: terminal,
    code: (url) =>
      `droid mcp add snip ${url} --type http \\\n  --header "${bearer}" --no-oauth`,
  },
  {
    app: "Amp",
    where: "Add this to ~/.config/amp/settings.json.",
    code: (url) => json({ "amp.mcpServers": { snip: { url, headers } } }),
  },
  {
    app: "Qwen Code",
    where: terminal,
    code: (url) =>
      `qwen mcp add --transport http snip ${url} \\\n  --header "${bearer}"`,
  },
];
