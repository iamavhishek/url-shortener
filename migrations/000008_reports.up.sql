-- People can report a link, and the operator can block it.
ALTER TABLE links ADD COLUMN blocked_at timestamptz;

CREATE TABLE reports (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL REFERENCES links(code) ON DELETE CASCADE,
    reason text NOT NULL,
    details text NOT NULL DEFAULT '',
    created_at timestamptz NOT NULL DEFAULT now(),
    closed_at timestamptz
);
CREATE INDEX reports_by_open ON reports(created_at DESC) WHERE closed_at IS NULL;
