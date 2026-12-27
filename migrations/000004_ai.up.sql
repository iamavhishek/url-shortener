-- What an API key may do. Existing keys keep every permission they had.
ALTER TABLE api_keys ADD COLUMN access text NOT NULL DEFAULT 'full'
    CHECK (access IN ('read', 'create', 'read_create', 'full'));

-- The AI assistant behind a click, or empty. With automated it is the
-- assistant's own bot, without it a person who followed a link in a chat.
ALTER TABLE click_events ADD COLUMN ai text NOT NULL DEFAULT '';

-- People can still be recognized in older clicks. Bots can't: their names were never stored.
UPDATE click_events e SET ai = h.name
FROM (VALUES
    ('chatgpt.com', 'ChatGPT'), ('chat.openai.com', 'ChatGPT'),
    ('claude.ai', 'Claude'),
    ('perplexity.ai', 'Perplexity'),
    ('gemini.google.com', 'Gemini'),
    ('copilot.microsoft.com', 'Copilot'),
    ('meta.ai', 'Meta AI'),
    ('chat.mistral.ai', 'Mistral'),
    ('grok.com', 'Grok'),
    ('chat.deepseek.com', 'DeepSeek')
) AS h(host, name)
WHERE NOT e.automated AND h.host = CASE WHEN e.referrer <> '' THEN e.referrer ELSE lower(e.source) END;
