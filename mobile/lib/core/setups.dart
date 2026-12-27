import 'dart:convert';

/// How an AI app connects to Snip's MCP server, from the app's own docs. The
/// same list as `web/src/ui/api/setups.ts`.
typedef Setup = ({String app, String where, String Function(String url) code});

const _terminal = 'Run this in a terminal on your computer.';
const _bearer = 'Authorization: Bearer YOUR_KEY';
const _headers = {'Authorization': 'Bearer YOUR_KEY'};

String _json(Object value) => const JsonEncoder.withIndent('  ').convert(value);
String _servers(Map<String, Object> snip) => _json({
  'mcpServers': {'snip': snip},
});

final List<Setup> setups = [
  (
    app: 'Claude Code',
    where: _terminal,
    code: (url) =>
        'claude mcp add --scope user --transport http snip $url \\\n  --header "$_bearer"',
  ),
  (
    app: 'Codex',
    where: 'Add this to ~/.codex/config.toml.',
    code: (url) =>
        '[mcp_servers.snip]\nurl = "$url"\nhttp_headers = { Authorization = "Bearer YOUR_KEY" }',
  ),
  (
    app: 'OpenCode',
    where: _terminal,
    code: (url) =>
        'opencode mcp add snip --global \\\n  --url $url \\\n  --header "Authorization=Bearer YOUR_KEY"',
  ),
  (
    app: 'Cursor',
    where: 'Add this to ~/.cursor/mcp.json.',
    code: (url) => _servers({'url': url, 'headers': _headers}),
  ),
  (
    app: 'VS Code',
    where: 'Add this to ~/.copilot/mcp-config.json.',
    code: (url) => _servers({
      'type': 'http',
      'url': url,
      'headers': _headers,
      'tools': ['*'],
    }),
  ),
  (
    app: 'Copilot CLI',
    where: _terminal,
    code: (url) =>
        'copilot mcp add --transport http \\\n  --header "$_bearer" \\\n  snip $url',
  ),
  (
    app: 'Gemini CLI',
    where: _terminal,
    code: (url) =>
        'gemini mcp add --scope user --transport http \\\n  --header "$_bearer" \\\n  snip $url',
  ),
  (
    app: 'Antigravity',
    where: 'Add this to ~/.gemini/config/mcp_config.json.',
    code: (url) => _servers({'serverUrl': url, 'headers': _headers}),
  ),
  (
    app: 'Zed',
    where: 'Add this to your Zed settings file.',
    code: (url) => _json({
      'context_servers': {
        'snip': {'url': url, 'headers': _headers},
      },
    }),
  ),
  (
    app: 'Devin (Windsurf)',
    where: 'Add this to ~/.config/devin/mcp_config.json.',
    code: (url) => _servers({'url': url, 'headers': _headers}),
  ),
  (
    app: 'Cline',
    where: 'In Cline, open MCP Servers, Configure, and add this.',
    code: (url) =>
        _servers({'type': 'streamableHttp', 'url': url, 'headers': _headers}),
  ),
  (
    app: 'Kiro',
    where: 'Add this to ~/.kiro/settings/mcp.json.',
    code: (url) => _servers({'url': url, 'headers': _headers}),
  ),
  (
    app: 'Factory Droid',
    where: _terminal,
    code: (url) =>
        'droid mcp add snip $url --type http \\\n  --header "$_bearer" --no-oauth',
  ),
  (
    app: 'Amp',
    where: 'Add this to ~/.config/amp/settings.json.',
    code: (url) => _json({
      'amp.mcpServers': {
        'snip': {'url': url, 'headers': _headers},
      },
    }),
  ),
  (
    app: 'Qwen Code',
    where: _terminal,
    code: (url) =>
        'qwen mcp add --transport http snip $url \\\n  --header "$_bearer"',
  ),
];
