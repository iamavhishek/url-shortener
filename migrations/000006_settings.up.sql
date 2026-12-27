-- Lets people turn off the ways their API keys can be used.
ALTER TABLE users
    ADD COLUMN api_enabled boolean NOT NULL DEFAULT true,
    ADD COLUMN mcp_enabled boolean NOT NULL DEFAULT true;
