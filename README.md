# Snip

Snip turns long URLs into short links. Guests can create links immediately. Sign in before creating a link to save it, track clicks or delete it later. Guest links remain active after a page reload, but the list disappears.

- **Links**: short codes or your own alias, QR codes as PNG or SVG, and campaign tags.
- **Analytics**: clicks per day, sources, countries, devices, bots and AI traffic, for all links together and for each one. Reports export as CSV.
- **API and MCP**: create links and read clicks from your own code or from an AI assistant, with separate keys for each.
- **Apps**: a web app and a Flutter app for iOS and Android, both with a light and a dark theme.

| Part | Built with |
| --- | --- |
| API | Go and PostgreSQL |
| Web app, in `web` | React, TypeScript, Zustand and Vite |
| Mobile app, in `mobile` | Flutter, Bloc, Freezed and Dio |

Snip runs on your own computer for now. See [Before you publish](#before-you-publish).

## Run Snip locally

Use Go 1.26 or newer, Bun 1.5 or newer, Apple Container, and OpenSSL. Run commands from the project root. Stop at the first failed check.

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

3. Apply pending SQL migrations. Run this before starting Go and after adding a migration.

   ```sh
   go run ./cmd/migrator
   ```

4. Build the web app. Go serves the result.

   ```sh
   (cd web && bun install --frozen-lockfile && bun run build)
   ```

5. Start Go. The first run downloads dependencies. Leave this terminal open, then open http://127.0.0.1:8080.

   ```sh
   go run ./cmd/api
   ```

6. To try the API without the web app, create a guest link in another terminal.

   ```sh
   curl -i http://127.0.0.1:8080/api/links \
     -H 'Content-Type: application/json' \
     -d '{"url":"https://example.org/"}'
   ```

   Expect HTTP 201 and a JSON object containing a code. Open http://127.0.0.1:8080/s/CODE with CODE replaced by that value. A local URL works only on your machine.

### Settings in .env

| Name | What it does |
| --- | --- |
| `ENV` | `prod` or `dev`. `dev` turns off every limit. Without it, Snip uses `prod` |
| `DATABASE_URL` | Where PostgreSQL runs |
| `JWT_SECRET` | Signs access tokens. At least 32 random bytes |
| `COOKIE_SECURE` | `false` only for local HTTP. Without it, the refresh cookie needs HTTPS |
| `TRUST_LOCAL_PROXY` | `true` only behind a proxy on the same machine. See [Approximate locations](#approximate-locations) |

## Backend folders

| Folder | What lives here |
| --- | --- |
| `cmd/api` | Server startup and wiring |
| `cmd/migrator` | A standalone command that applies pending SQL migrations |
| `internal/config` | Settings from the environment and .env |
| `internal/db` | PostgreSQL connection pool |
| `internal/handler` | Routes, HTTP helpers, handlers, the MCP server and API tests |
| `internal/model` | Data types shared by repositories and handlers |
| `internal/repository` | Database queries for users, sessions, links, clicks and keys |
| `migrations` | Versioned SQL embedded in the migrator command |

Run `go run ./cmd/migrator` from the project root before starting the API and after adding a migration. This command needs only DATABASE_URL. The API does not change the schema on startup.

## Follow a request in Go

1. Start in `cmd/api/main.go`. The main function calls config.Load to read settings and db.Open to connect through database/sql and pgx. It then builds the repositories in `internal/repository` and passes them to the handler. Pending SQL migrations are applied separately by `cmd/migrator/main.go`.
2. In `internal/handler/routes.go`, net/http matches POST /api/links to createLink. A handler is a method that reads a request and writes a response. The receiver (*Handler) lets that method use the same repositories and settings as the other handlers.
3. In `internal/handler/links.go`, createLink calls readBody from `internal/handler/http.go`. This helper decodes JSON into a struct, a group of named fields. The handler checks the URL, picks a code and asks the link repository to insert the row. The SQL lives in `internal/repository/link.go`, where placeholders like $1 keep values separate from SQL commands.
4. Scan copies the returned timestamp into the Go value. The ampersand in &item.Created gives Scan the location to write to. An error value of nil means the operation succeeded.
5. respond writes JSON. Visiting the short URL calls redirect, which asks the repository to increment clicks and sends HTTP 302 with the original URL.

Read `internal/handler/auth.go` next. Sign-up (`signup.go`) asks for a first name, last name, email, optional phone number and password. The phone number is stored without spaces or punctuation, and nothing uses it yet. Accounts made before this have no name and still work. Registration stores an Argon2id password hash (`password.go`). An older bcrypt hash still works and is replaced at the next login. `limit.go` holds the limits for login and for API keys. It allows 5 wrong passwords for one email from one address, and 30 wrong passwords or sign-ups from one address, every 15 minutes. After that the API answers 429 with a Retry-After header. The counts live in memory, so a restart clears them. `ENV=dev` in `.env` turns these limits off. With `ENV=prod`, or no ENV, they are on. Login returns a 15-minute JWT and sets a rotating refresh cookie. The browser keeps the JWT in memory. Logout revokes the refresh token. An already issued JWT remains valid until it expires.

## Work on the web app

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

## Run the iOS and Android app

The Flutter app is in `mobile` and uses this same API. With the API running, open a simulator or emulator, then run `flutter run` in that folder. See [mobile/README.md](mobile/README.md).

## Client walkthrough

Open the app while signed out. The home page has a field to shorten a link, the visitor's own short links, the feature list, an example report with sample data, and answers to common questions. Paste a URL to create a real guest link, then copy it from Your short links before leaving or reloading the page. The QR button next to Copy shows a code to scan or download as PNG or SVG. It is made in the browser. A code for a localhost address can't be opened from a phone. Guests see no analytics for their own links.

Log in at `/login` or create an account at `/signup` to open the dashboard. A dashboard address opened while signed out shows the login page and continues there afterwards. Each page has its own address (`/dashboard`, `/dashboard/links`, `/dashboard/activity`, `/dashboard/api`, `/dashboard/mcp` and `/dashboard/settings`). Every link also has its own page at `/dashboard/links/<code>`, and `?link=<code>` picks one link in Activity. Old `/dashboard/analytics` addresses open Home or the link's page. New link opens the form at the top of the Links page; links made there are saved and collect analytics. A new account starts with three steps: create a link, share it, see who clicks. Home then opens with the clicks since the last visit, followed by the analytics for all links together: a daily chart, top links, latest clicks, tips, referrers, countries and devices. The last visit is remembered in the browser as click counts for each link, so another browser starts fresh. Explore sample data temporarily switches an account without clicks into preview mode, with clearly labeled sample traffic computed in the browser. Change the date range, select a link under Top links and open Activity to see its details. Sample CSVs are labeled. Sample links are read-only and never create real redirects.

## Link analytics

Sign in and use New link. In Links, click a link's name or trend to open that link's own analytics page, or choose Tag campaign in its menu to generate a shareable campaign URL. For example, adding `?utm_source=newsletter&utm_campaign=launch` to the short link identifies a distribution channel. These public labels are self-reported and can be changed. Keep personal information out of them.

Home and each link's page show the last 7, 30 or 90 UTC calendar days including today, or all time since the first recorded click. The comparison uses the prior full period. Export CSV includes daily counts and up to 10 rows per breakdown. Activity shows the latest 25 matching clicks. Use Refresh to load new traffic. The lifetime total includes older clicks recorded before the analytics migration, repeated visits and bots. Guest links keep counts only.

A successful GET redirect for a saved link records the time, referring hostname, source and campaign labels, country and client categories. HEAD requests do not count. The app does not save raw visitor IP addresses, full referring URLs or raw user agents in the event table. Missing referrers, private addresses and hidden device details may appear as unknown. Bot detection is a heuristic. Events stay in PostgreSQL until their link is deleted.

### AI traffic

Reports have two lists about AI. From AI chats counts people who followed a link from an assistant such as ChatGPT, Claude or Perplexity. AI bots counts visits by the assistants' own bots, by name. Hide bots leaves out the second list. Both are estimates: many AI apps send no referrer, and those clicks appear as Direct or unknown. Older bot clicks cannot be named, because Snip does not store raw user agents.

### Quick search

Press ⌘K (Ctrl K on Windows and Linux) in the dashboard to jump to a page or link, or to create a link.

### Site icons

The dashboard shows each linked site's `/favicon.ico`, loaded by the browser straight from that site without a referrer. Snip uses no icon service and the server fetches nothing. Sites without that file show their first letter.

### Settings

The gear next to your name opens Settings:

- **Profile**: name, email and phone. A new email asks for the current password.
- **Password**: asks for the current one and signs out every other browser and device. An access token that was already handed out there can still work for up to 15 minutes.
- **API and MCP**: turns either one off for the whole account. The server then answers its keys with 403, and the page leaves the sidebar. Keys are kept and work again when it is turned back on.
- **Theme**: system, light or dark, remembered in the browser.

The mobile app has the same page behind the round button at the top right. There the theme is remembered on the device, and Log out is at the bottom. Both apps ask before logging out.

### Developer API

Open API in the dashboard to create a key, then call `/api/v1` from your own code. The page shows examples in cURL, JavaScript, Python, Go, C# and Dart.

```sh
export SNIP_API_KEY='snip_...'
curl http://127.0.0.1:8080/api/v1/links \
  -H "Authorization: Bearer $SNIP_API_KEY" \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.org/","alias":"my-link"}'
```

| Request | Result |
| --- | --- |
| `POST /api/v1/links` | Creates a link from `url` and an optional `alias`. 201, or 409 when the alias is taken |
| `GET /api/v1/links` | `{"links": [...]}`, newest first |
| `GET /api/v1/links/{code}` | One link |
| `DELETE /api/v1/links/{code}` | Deletes a link and its clicks. 204 |
| `GET /api/v1/analytics` | A report. Optional `code`, `days` (7, 30, 90 or `all`) and `excludeBots=true` |
| `GET /api/v1/openapi.json` | The OpenAPI description of all of the above. Needs no key |

Each account can have up to 10 API keys and 10 MCP keys. The full key is shown once, and the database stores only its SHA-256 hash. A key cannot manage keys or sign in. Deleting a key stops it at once. Keep keys on a server: browsers on other sites cannot call the API.

Choose what a key may do when you create it. A request beyond that answers 403.

| Access | Read links and reports | Create links | Delete links |
| --- | --- | --- | --- |
| Read and create | Yes | Yes | No |
| Read only | Yes | No | No |
| Create only | No | Yes | No |
| Full access | Yes | Yes | Yes |

Keys made before this choice existed have full access.

All keys of an account share one limit: 120 requests a minute and 100 new links an hour. Above that the API answers 429 with a Retry-After header. The counts live in memory, and `ENV=dev` turns them off. Errors use `{"error": "..."}`.

### Connect an AI assistant

Snip has an MCP server at `/mcp`, so an assistant can use your links. Open MCP in the dashboard, create a key with Read and create access, then connect Claude Code like this:

```sh
claude mcp add --scope user --transport http snip http://127.0.0.1:8080/mcp \
  --header "Authorization: Bearer $SNIP_MCP_KEY"
```

MCP keys start with `snip_mcp_` and only work here. API keys only work on `/api/v1`. The MCP page has the setup for Codex, OpenCode, Cursor, VS Code, Copilot CLI, Gemini CLI, Antigravity, Zed, Devin (Windsurf), Cline, Kiro, Factory Droid, Amp and Qwen Code too.

| Tool | What it does | Access it needs |
| --- | --- | --- |
| `create_link` | Makes a short link | Create |
| `list_links` | Finds links and their clicks | Read |
| `get_report` | Clicks per day and where they came from | Read |
| `tag_link` | Adds a source and campaign to a short link | Read |
| `delete_link` | Deletes a link and its clicks | Full |

An assistant only sees the tools its key allows. The API limits count here too. Apps that connect through a web login, such as Claude on the web, cannot use this server, because it only accepts a key in a header. They also cannot reach an address on your own machine.

### Approximate locations

Run `./scripts/geo.sh` from the project root and restart Go to install or refresh the optional [IPLocate IP to Country](https://github.com/iplocate/ip-address-databases/tree/main/ip-to-country) database. It is saved as `data/country.mmdb` and excluded from version control. IP address data is powered by [IPLocate.io](https://www.iplocate.io) and licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The license requires the IPLocate.io link on Home, link pages and Activity. Countries are approximate, especially for VPNs and mobile networks.

The database has countries only. Clicks recorded earlier with the DB-IP database keep their region and city in PostgreSQL, and Activity still shows them.

A browser visiting localhost has no public visitor address. The server ignores forwarded addresses by default. Only set `TRUST_LOCAL_PROXY=true` when the API is reachable exclusively through a trusted loopback reverse proxy that overwrites X-Real-IP with the client address. Behind a proxy without this setting, all visitors share one login limit. The address is used only for local lookup and login limits.

## Check changes

From the project root, run the fast checks first.

```sh
go vet ./...
go test -v -run 'TestValidation|TestTokens' ./...
```

Use the isolated database created by scripts/db.sh. The integration tests run the migrator and write test records. Use a dedicated database.

```sh
TEST_DATABASE_URL='postgres://snip:snip@127.0.0.1:55432/snip_test?sslmode=disable' go test -count=1 -v ./...
```

Check for skipped tests. Database tests need TEST_DATABASE_URL and the location test needs data/country.mmdb. Stop the API with Ctrl+C and stop the local database with container stop snip-db.

### Browser regression tests

Stop the development server on port 8080 first. Build the web app, migrate the test database and start Go against it from the project root.

```sh
(cd web && bun run build)
DATABASE_URL='postgres://snip:snip@127.0.0.1:55432/snip_test?sslmode=disable' go run ./cmd/migrator
DATABASE_URL='postgres://snip:snip@127.0.0.1:55432/snip_test?sslmode=disable' go run ./cmd/api
```

In a second terminal, run the following. These tests create accounts and links in the running server's database. Use the test database only.

```sh
cd web
bun run playwright install chromium
bun run test:browser
```

The tests use 375px and 1360px viewports. Set CHROMIUM to an existing Chromium executable to skip the browser download. Set BASE_URL to test a server at another address.

## Before you publish

Snip is not ready for public hosting yet.

For the website:

- [ ] Limit how many links guests and signed-in people can create on the site. Only API and MCP keys have a limit now.
- [ ] Add a way to report and block harmful links.
- [ ] Add a password reset by email. Without it, a forgotten password locks the account for good.
- [ ] Set up a server, a domain, HTTPS and deployment. The API listens only on `127.0.0.1:8080`, so it needs an HTTPS proxy on the same machine.
- [ ] Set `ENV=prod` and `COOKIE_SECURE=true`, and use a new `JWT_SECRET` and a strong database password.
- [ ] Back up the production database.
- [ ] Publish a privacy policy. Snip records clicks with their country, source and device.
- [ ] Decide on the domain and whether links keep `/s/`. A later change can break shared links and printed QR codes.

For the App Store and Google Play:

- [ ] Let people delete their account in the app.
- [ ] Sign Android release builds with your own key. They use the debug key now.
- [ ] Build with `--dart-define=SNIP_SERVER=https://<your domain>`.
