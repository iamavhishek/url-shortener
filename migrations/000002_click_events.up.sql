CREATE TABLE click_events (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL REFERENCES links(code) ON DELETE CASCADE,
    clicked_at timestamptz NOT NULL DEFAULT now(),
    referrer text NOT NULL,
    source text NOT NULL,
    campaign text NOT NULL,
    device text NOT NULL,
    browser text NOT NULL,
    os text NOT NULL,
    automated boolean NOT NULL,
    country text NOT NULL DEFAULT '',
    region text NOT NULL DEFAULT '',
    city text NOT NULL DEFAULT ''
);
CREATE INDEX click_events_by_link_time ON click_events(code, clicked_at DESC);
