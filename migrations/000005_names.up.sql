-- Accounts made before sign-up asked for a name keep empty ones.
ALTER TABLE users
    ADD COLUMN first_name text NOT NULL DEFAULT '',
    ADD COLUMN last_name text NOT NULL DEFAULT '',
    ADD COLUMN phone text NOT NULL DEFAULT '';
