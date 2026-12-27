-- A key works for the API or for AI assistants (MCP), never both. Keys made
-- before this were made on the API page.
ALTER TABLE api_keys
    ADD COLUMN kind text NOT NULL DEFAULT 'api' CHECK (kind IN ('api', 'mcp'));
