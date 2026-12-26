# Snip

Snip turns long URLs into short links. Guests can create links immediately. Sign in before creating a link to save it, track clicks or delete it later. Guest links remain active after a page reload, but the list disappears.

## Run the Go API locally

Use Go 1.26 or newer, Apple Container, and OpenSSL. Run commands from the project root. Stop at the first failed check.

1. Create the local settings once. This command leaves an existing .env untouched.

   ```sh
   if [ ! -e .env ]; then
     (umask 077 && sed "s/^JWT_SECRET=$/JWT_SECRET=$(openssl rand -hex 32)/" .env.example > .env)
   fi
   ```

   DATABASE_URL tells Go where to connect. JWT_SECRET signs access tokens. Keep .env private. COOKIE_SECURE=false is for local HTTP development only.

2. Run the database script. It starts a dedicated Apple container named snip-db, keeps data in snip-data and creates separate snip and snip_test databases. Look for a ready value of 1. Run the same command after restarting your Mac.

   ```sh
   ./scripts/db.sh
   ```

3. Start Go. The first run downloads dependencies. Startup applies pending SQL migrations automatically. Leave this terminal open.

   ```sh
   go run ./cmd/api
   ```

4. In another terminal, create a guest link.

   ```sh
   curl -i http://127.0.0.1:8080/api/links \
     -H 'Content-Type: application/json' \
     -d '{"url":"https://example.org/"}'
   ```

   Expect HTTP 201 and a JSON object containing a code. Open http://127.0.0.1:8080/s/CODE with CODE replaced by that value. A local URL works only on your machine.

## Backend folders

| Folder | What lives here |
| --- | --- |
| `cmd/api` | Server startup and wiring |
| `cmd/migrator` | A standalone command for applying pending migrations |
| `internal/config` | Settings from the environment and .env |
| `internal/db` | PostgreSQL connection pool and migration runner |
| `internal/handler` | Routes, HTTP helpers, handlers and API tests |
| `internal/model` | Data types shared by repositories and handlers |
| `internal/repository` | Database queries for users, sessions and links |
| `migrations` | Versioned SQL embedded in both commands |

To apply pending migrations without starting the server, run `go run ./cmd/migrator` from the project root. This command needs only DATABASE_URL. The API also runs migrations on startup, so this separate step is optional.

## Follow a request in Go

1. Start in `cmd/api/main.go`. The main function calls config.Load to read settings, db.Migrate to apply pending SQL and db.Open to connect through database/sql and pgx. It then builds the repositories in `internal/repository` and passes them to the handler.
2. In `internal/handler/routes.go`, net/http matches POST /api/links to createLink. A handler is a method that reads a request and writes a response. The receiver (*Handler) lets that method use the same repositories and settings as the other handlers.
3. In `internal/handler/links.go`, createLink calls readBody from `internal/handler/http.go`. This helper decodes JSON into a struct, a group of named fields. The handler checks the URL, picks a code and asks the link repository to insert the row. The SQL lives in `internal/repository/link.go`, where placeholders like $1 keep values separate from SQL commands.
4. Scan copies the returned timestamp into the Go value. The ampersand in &item.Created gives Scan the location to write to. An error value of nil means the operation succeeded.
5. respond writes JSON. Visiting the short URL calls redirect, which asks the repository to increment clicks and sends HTTP 302 with the original URL.

Read `internal/handler/auth.go` next. Registration stores a bcrypt password hash. Login returns a 15-minute JWT and sets a rotating refresh cookie. The browser keeps the JWT in memory. Logout revokes the refresh token. An already issued JWT remains valid until it expires.

## Run the React interface

The frontend is written in strict TypeScript. Use Bun 1.5 and Node 22.18 or newer. Bun manages packages and scripts. The frontend tests use Node’s built-in test runner, which runs TypeScript files directly from Node 22.18. Keep Go running. In another terminal run

```sh
cd web
bun install --frozen-lockfile
bun run typecheck
bun run test
bun run dev
```

Open the address printed by Vite. The dev server forwards /api/ and /s/ to Go. To serve the built interface from Go, run bun run build from web and open http://127.0.0.1:8080/. The build stops on type errors. Keep the generated bun.lock for repeatable installs.

Code in web/src is split into three layers. `ui` renders and imports from `state`. `state` holds the session, links and report loading and imports from `repo`. `repo` calls the API. Shared types live in `types.ts`. A test fails if a file breaks these import rules.

## Client walkthrough

Open the app while signed out. The home page has a field to shorten a link, the visitor's own short links, the feature list, an example report with sample data, and answers to common questions. Paste a URL to create a real guest link, then copy it from Your short links before leaving or reloading the page. Guests see no analytics for their own links.

Sign in to open the dashboard. Create links there to save them and collect analytics. A new account starts at zero. Explore sample data temporarily switches an empty account into preview mode, with clearly labeled sample traffic computed in the browser. Change the date range, select a link under Top links and open Activity to see its details. Sample CSVs are labeled. Sample links are read-only and never create real redirects.

## Link analytics

Sign in and use New link. In Links, use the chart button for one link or the tag button to generate a shareable campaign URL. For example, adding `?utm_source=newsletter&utm_campaign=launch` to the short link identifies a distribution channel. These public labels are self-reported and can be changed. Keep personal information out of them.

Overview shows 7, 30 or 90 UTC calendar days including today. The comparison uses the prior full period. Export CSV includes daily counts and up to 10 rows per breakdown. Activity shows the latest 25 matching clicks. Use Refresh to load new traffic. The lifetime total includes older clicks recorded before the analytics migration, repeated visits and bots. Guest links keep counts only.

A successful GET redirect for a saved link records the time, referring hostname, source and campaign labels, approximate location and client categories. HEAD requests do not count. The app does not save raw visitor IP addresses, full referring URLs or raw user agents in the event table. Missing referrers, private addresses and hidden device details may appear as unknown. Bot detection is a heuristic. Events stay in PostgreSQL until their link is deleted.

### Approximate locations

Run `./scripts/geo.sh` from the project root and restart Go to install or refresh the optional [DB-IP City Lite](https://db-ip.com/db/download/ip-to-city-lite) database. The download is excluded from version control. Pass a release month such as `2026-12` if needed. [IP Geolocation by DB-IP](https://db-ip.com) is approximate, especially for VPNs and mobile networks.

A browser visiting localhost has no public visitor address. The server ignores forwarded addresses by default. Only set `TRUST_LOCAL_PROXY=true` when the API is reachable exclusively through a trusted loopback reverse proxy that overwrites X-Real-IP with the client address. The address is used only for local lookup.

## Check changes

From the project root, run the fast checks first.

```sh
go vet ./...
go test -v -run 'TestValidation|TestTokens' ./...
```

Use the isolated database created by scripts/db.sh. The integration test applies migrations and writes test records. Use a dedicated database.

```sh
TEST_DATABASE_URL='postgres://snip:snip@127.0.0.1:55432/snip_test?sslmode=disable' go test -count=1 -v ./...
```

Check for skipped tests. Database tests need TEST_DATABASE_URL and the location test needs data/city.mmdb. Stop the API with Ctrl+C and stop the local database with container stop snip-db.

### Browser regression tests

Stop the development server on port 8080 first. Build the web app and start Go against the test database from the project root.

```sh
(cd web && bun run build)
DATABASE_URL='postgres://snip:snip@127.0.0.1:55432/snip_test?sslmode=disable' go run ./cmd/api
```

In a second terminal, run the following. These tests create accounts and links in the running server's database. Use the test database only.

```sh
cd web
bun run playwright install chromium
bun run test:browser
```

The tests use 375px and 1360px viewports. Set CHROMIUM to an existing Chromium executable to skip the browser download.

This is a local learning project. Before public hosting, review guest abuse controls, rate limits, HTTPS, cookie settings and database credentials.
