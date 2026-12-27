-- Without a kind, a key for assistants would work on the whole API.
DELETE FROM api_keys WHERE kind = 'mcp';
ALTER TABLE api_keys DROP COLUMN kind;
