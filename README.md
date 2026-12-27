# Snip

Snip turns long URLs into short links. Guests can create links immediately. Sign in before creating a link to save it, track clicks or delete it later. Guest links remain active after a page reload, but the list disappears.

- **Links**: short codes or your own alias, QR codes as PNG or SVG, and campaign tags.
- **Analytics**: clicks per day, sources, countries, devices, bots and AI traffic, for all links together and for each one. Reports export as CSV.
- **API and MCP**: create links and read clicks from your own code or from an AI assistant, with separate keys for each.
- **Apps**: a web app and a Flutter app for iOS and Android, both with a light and a dark theme.

To run it on your own computer, read on. To put it on the internet, see [Deploy](#deploy).

**Contents:** [Tech stack](#tech-stack) · [How it fits together](#how-it-fits-together) · [Run everything](#run-everything) · [Build everything](#build-everything) · [Settings](#settings-in-env) · [Deploy](#deploy) · [Tests](#check-changes)

## Tech stack

### Backend

| What | Used for |
| --- | --- |
| [Go](https://go.dev) 1.26 or newer | The API server and the command-line tools. Routing is the standard `net/http`, without a web framework |
| [PostgreSQL](https://www.postgresql.org) 17 | All data |
| [pgx](https://github.com/jackc/pgx) 5 through `database/sql` | Database access with plain SQL, without an ORM |
| [golang-migrate](https://github.com/golang-migrate/migrate) 4 | Versioned schema changes in `migrations` |
| [golang-jwt](https://github.com/golang-jwt/jwt) 5 | Access tokens that last 15 minutes |
| `golang.org/x/crypto` | Argon2id password hashes |
| [MCP Go SDK](https://github.com/modelcontextprotocol/go-sdk) 1.9 | The server for AI assistants at `/mcp` |
| [maxminddb-golang](https://github.com/oschwald/maxminddb-golang) | Local country lookup |
| [godotenv](https://github.com/joho/godotenv) | Reads `.env` in development |

### Web app, in `web`

| What | Used for |
| --- | --- |
| [React](https://react.dev) 19 with the React Compiler | The interface |
| [TypeScript](https://www.typescriptlang.org) 7, strict | All code, tests included |
| [Zustand](https://zustand.docs.pmnd.rs) 5 | Shared state |
| [Vite](https://vite.dev) 8 | Development server and production build |
| [Tailwind CSS](https://tailwindcss.com) 4 and plain CSS | Styles |
| [Lucide](https://lucide.dev), [Onest](https://fontsource.org/fonts/onest), [qrcode.react](https://github.com/zpao/qrcode.react) | Icons, font and QR codes |
| [Bun](https://bun.sh) 1.5 | Packages and scripts |
| Node.js 22.18 or newer, [Playwright](https://playwright.dev) | Unit tests and browser tests |

### Mobile app, in `mobile`

| What | Used for |
| --- | --- |
| [Flutter](https://flutter.dev) 3.50 and Dart 3.14 | One app for iOS 15 and Android 7 or newer |
| [flutter_bloc](https://bloclibrary.dev) 9 and bloc_concurrency | State |
| [Freezed](https://pub.dev/packages/freezed) and json_serializable | Data classes and JSON, generated with build_runner |
| [Dio](https://pub.dev/packages/dio) 5 | Requests to the API |
| [go_router](https://pub.dev/packages/go_router) | Navigation |
| flutter_secure_storage, shared_preferences | Refresh token, and settings on the device |
| qr_flutter, share_plus, url_launcher | QR codes, sharing and opening web pages |
| bloc_test, mocktail, integration_test | Tests |

### Hosting, in `deploy`

| What | Used for |
| --- | --- |
| [Docker](https://www.docker.com) and Compose | Runs every part on one Linux server |
| [Caddy](https://caddyserver.com) 2 | HTTPS certificates and the reverse proxy |
| Any email service with SMTP | Password emails |

## How it fits together

```text
 Browser ───────┐
 iOS, Android ──┼── HTTPS ──> Caddy ──> Go server ──> PostgreSQL
 Your own code ─┤             (only on  /            web app from web/dist
 AI assistants ─┘             a server) /<code>      short links
                                        /api         web and mobile apps
                                        /api/v1      your code, with an API key
                                        /mcp         assistants, with an MCP key
```

One Go server does everything, so there is no separate web server to run. The web and mobile apps have the same layers: `ui` shows things, `state` decides, and `repo` talks to the API. A test in each fails when a file breaks that order.

| Folder | What is in it |
| --- | --- |
| `cmd`, `internal`, `migrations` | The backend. See [Backend folders](#backend-folders) |
| `web` | The web app |
| `mobile` | The iOS and Android app. It has its own [README](mobile/README.md) |
| `scripts` | Starts the local database, downloads the country database |
| `deploy`, `Dockerfile` | Hosting |

## Run everything

Run commands from the project root unless a step says otherwise. Stop at the first one that fails.

### 1. Install the tools

| For | You need |
| --- | --- |
| Backend | Go 1.26 or newer, OpenSSL, and either [Apple container](https://github.com/apple/container) (Mac with Apple silicon) or Docker |
| Web app | Bun 1.5 or newer. For its tests also Node.js 22.18 or newer |
| Mobile app | Flutter 3.50 or newer. Xcode for iOS, Android Studio with its SDK and Java 17 for Android. Check with `flutter doctor` |

### 2. Get the code and create the settings

```sh
git clone https://github.com/iamavhishek/url-shortener.git
cd url-shortener
if [ ! -e .env ]; then
  (umask 077 && sed "s/^JWT_SECRET=$/JWT_SECRET=$(openssl rand -hex 32)/" .env.example > .env)
fi
```

This makes a private `.env` with a random secret, and leaves an existing one alone. Never commit it.

### 3. Start the database

On a Mac with Apple container:

```sh
./scripts/db.sh
```

It starts a container named `snip-db` on port 55432 with two databases: `snip` for you and `snip_test` for tests. Your data stays in the volume `snip-data`. Run it again after restarting the Mac.

With Docker, on any system:

```sh
docker run -d --name snip-db -p 127.0.0.1:55432:5432 \
  -v snip-data:/var/lib/postgresql/data \
  -e POSTGRES_USER=snip -e POSTGRES_PASSWORD=snip -e POSTGRES_DB=snip \
  postgres:17-alpine
until docker exec snip-db pg_isready -h 127.0.0.1 -U snip; do sleep 1; done
docker exec snip-db createdb -U snip snip_test
```

After a restart, `docker start snip-db` is enough.

### 4. Create the tables

```sh
go run ./cmd/migrator
```

Run this again whenever you get new code. The API doesn't change the tables by itself.

### 5. Start the server and the web app

```sh
(cd web && bun install --frozen-lockfile && bun run build)
go run ./cmd/api
```

Open <http://127.0.0.1:8080>. The first start downloads the Go packages. Leave this terminal open, and stop the server with Ctrl+C.

To check the API alone, in a second terminal:

```sh
curl -i http://127.0.0.1:8080/api/links \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.org/"}'
```

This answers 201 with a `code`. Open `http://127.0.0.1:8080/<code>`.

Optional: `./scripts/geo.sh` downloads the country database. Restart the server after it.

### 6. Work on the web app with live reload

Keep the server from step 5 running. In a second terminal:

```sh
cd web
bun run dev
```

Open the address it prints. Changes in `web/src` show at once, and requests go to the Go server.

### 7. Start the mobile app

Keep the server running and open an iOS simulator or Android emulator. Then:

```sh
cd mobile
flutter pub get
flutter devices
flutter run -d <device id>
```

The app finds the server on your computer by itself. For a real phone or another server, see [mobile/README.md](mobile/README.md).

## Build everything

| Part | Command | Result |
| --- | --- | --- |
| Web app | `cd web && bun install --frozen-lockfile && bun run build` | `web/dist` |
| Server and tools | `go build -trimpath -ldflags="-s -w" -o bin/ ./cmd/...` | `bin/api`, `bin/migrator`, `bin/moderate` |
| Everything for a server | `docker build -t snip .` | One image with the server, the tools, the web app and the country database |
| Android app to install | `cd mobile && flutter build apk --release --dart-define=SNIP_SERVER=https://<your domain>` | `mobile/build/app/outputs/flutter-apk/app-release.apk` |
| Android app for Google Play | `cd mobile && flutter build appbundle --release --dart-define=SNIP_SERVER=https://<your domain>` | `mobile/build/app/outputs/bundle/release/app-release.aab` |
| iOS app | `cd mobile && flutter build ipa --release --dart-define=SNIP_SERVER=https://<your domain>` | `mobile/build/ios/ipa` |

- **Server:** run `bin/api` from a folder that contains `web/dist`, and `data/country.mmdb` for countries. To build for a Linux server from another system, put `CGO_ENABLED=0 GOOS=linux GOARCH=amd64` in front of the command, or `arm64`.
- **Privacy policy:** set `VITE_OPERATOR_NAME` and `VITE_CONTACT_EMAIL` when you build the web app. The policy shows them.
- **Mobile:** without `SNIP_SERVER`, the app looks for a server on your own computer. Android store builds need your own key and iOS builds an Apple developer account. Both are explained in [mobile/README.md](mobile/README.md#build-it).

### Settings in .env

| Name | What it does |
| --- | --- |
| `ENV` | `prod` or `dev`. `dev` turns off every limit. Without it, Snip uses `prod` |
| `DATABASE_URL` | Where PostgreSQL runs |
| `JWT_SECRET` | Signs access tokens. At least 32 random bytes |
| `COOKIE_SECURE` | `false` only for local HTTP. Without it, the refresh cookie needs HTTPS |
| `LISTEN_ADDR` | Where the API listens. Without it, `127.0.0.1:8080` |
| `PUBLIC_URL` | The address people use, such as `https://snip.example`. Short links in the API and links in emails start with it. Required together with `SMTP_HOST` |
| `TRUST_LOCAL_PROXY` | `true` only behind a proxy on the same machine. See [Approximate locations](#approximate-locations) |
| `TRUSTED_PROXIES` | Addresses or networks of proxies elsewhere, separated by commas |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `MAIL_FROM` | The email service that sends password links. Port 587 uses STARTTLS, 465 uses TLS |

Without `SMTP_HOST`, `ENV=dev` writes the email to the terminal, so you can try the password reset locally. With `ENV=prod` the reset is off.

## Backend folders

| Folder | What lives here |
| --- | --- |
| `cmd/api` | Server startup and wiring |
| `cmd/migrator` | A standalone command that applies pending SQL migrations |
| `cmd/moderate` | Lists reported links, and blocks or unblocks them |
| `internal/config` | Settings from the environment and .env |
| `internal/db` | PostgreSQL connection pool |
| `internal/handler` | Routes, HTTP helpers, handlers, the MCP server and API tests |
| `internal/mail` | Sends emails through SMTP |
| `internal/model` | Data types shared by repositories and handlers |
| `internal/repository` | Database queries for users, sessions, links, clicks, keys, reports and password resets |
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

See [Run everything](#run-everything) for the development server. Before you commit:

```sh
cd web
bun run typecheck
bun run test
```

The unit tests use Node's built-in test runner, which reads TypeScript directly. The build stops on type errors. Keep the generated bun.lock for repeatable installs.

Code in web/src is split into three layers. `ui` renders and imports from `state`. `state` holds the session, links and report loading and imports from `repo`. `repo` calls the API. Shared types live in `types.ts`. A test fails if a file breaks these import rules.

## Client walkthrough

Open the app while signed out. The home page has a field to shorten a link, the visitor's own short links, the feature list, an example report with sample data, and answers to common questions. Paste a URL to create a real guest link, then copy it from Your short links before leaving or reloading the page. The QR button next to Copy shows a code to scan or download as PNG or SVG. It is made in the browser. A code for a localhost address can't be opened from a phone. Guests see no analytics for their own links.

Log in at `/login` or create an account at `/signup` to open the dashboard. A dashboard address opened while signed out shows the login page and continues there afterwards. Each page has its own address (`/dashboard`, `/dashboard/links`, `/dashboard/activity`, `/dashboard/api`, `/dashboard/mcp` and `/dashboard/settings`). Every link also has its own page at `/dashboard/links/<code>`, and `?link=<code>` picks one link in Activity. Old `/dashboard/analytics` addresses open Home or the link's page. New link opens the form at the top of the Links page; links made there are saved and collect analytics. A new account starts with three steps: create a link, share it, see who clicks. Home then opens with the clicks since the last visit, followed by the analytics for all links together: a daily chart, top links, latest clicks, tips, referrers, countries and devices. The last visit is remembered in the browser as click counts for each link, so another browser starts fresh. Explore sample data temporarily switches an account without clicks into preview mode, with clearly labeled sample traffic computed in the browser. Change the date range, select a link under Top links and open Activity to see its details. Sample CSVs are labeled. Sample links are read-only and never create real redirects.

Short links sit at the root: `/<code>`. Names of pages, such as `login` or `privacy`, can't be used as an alias. Links in the older form `/s/<code>` keep working, so nothing already shared or printed breaks.

### Limits

| Who | Limit |
| --- | --- |
| Guests | 10 links a day from one address |
| Accounts | No limit on links |
| API and MCP keys | No limit on links, 120 requests a minute for the whole account |
| Log in and sign up | 5 wrong passwords for one email and 30 for one address, every 15 minutes |
| Password emails | 3 an hour for one email, 10 an hour from one address |
| Reports | 10 an hour from one address |

The counts live in memory, so a restart clears them. `ENV=dev` turns them all off.

### Forgot password

The login page links to `/forgot`. Snip emails a link that works once, for one hour. The answer is the same whether or not the email has an account. Choosing a new password logs the account out everywhere. API and MCP keys keep working.

### Reported links

Anyone can report a link at `/report`. The server logs a line for each report. Look at the open ones and decide:

```sh
go run ./cmd/moderate                  # list open reports
go run ./cmd/moderate block CODE       # stop the link and close its reports
go run ./cmd/moderate dismiss CODE     # close its reports, keep the link
go run ./cmd/moderate unblock CODE
```

A blocked link shows a warning instead of opening. Its owner sees it marked as blocked and can't delete it, so the name can't be used again.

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

All keys of an account share one limit: 120 requests a minute. Above that the API answers 429 with a Retry-After header. The counts live in memory, and `ENV=dev` turns them off. Errors use `{"error": "..."}`.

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

An assistant only sees the tools its key allows. The API limit counts here too. Apps that connect through a web login, such as Claude on the web, cannot use this server, because it only accepts a key in a header. They also cannot reach an address on your own machine.

### Approximate locations

Run `./scripts/geo.sh` from the project root and restart Go to install or refresh the optional [IPLocate IP to Country](https://github.com/iplocate/ip-address-databases/tree/main/ip-to-country) database. It is saved as `data/country.mmdb` and excluded from version control. IP address data is powered by [IPLocate.io](https://www.iplocate.io) and licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The license requires the IPLocate.io link on Home, link pages and Activity. Countries are approximate, especially for VPNs and mobile networks.

The database has countries only. Clicks recorded earlier with the DB-IP database keep their region and city in PostgreSQL, and Activity still shows them.

A browser visiting localhost has no public visitor address. The server ignores forwarded addresses by default. Set `TRUST_LOCAL_PROXY=true` only when the API is reached through a reverse proxy on the same machine that overwrites X-Real-IP with the client address. For a proxy elsewhere, such as in another container, name its network in `TRUSTED_PROXIES`. Behind a proxy without either setting, all visitors share one set of limits. The address is used only for local lookup and limits.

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

## Deploy

`deploy` runs everything on one Linux server with Docker Compose: Snip, PostgreSQL, daily backups, and [Caddy](https://caddyserver.com), which gets and renews the HTTPS certificate.

You need:

- a domain, with an A record (and AAAA for IPv6) that points to the server
- a server with Docker 27 or newer and its Compose plugin, with ports 80 and 443 open and at least 2 GB of memory for the build
- an email service with SMTP, and its SPF and DKIM records on your domain, or password emails land in spam

1. Copy the project to the server and create the settings. The file explains each one.

   ```sh
   cd deploy
   (umask 077 && cp .env.example .env)
   ```

2. Fill in `.env`. Use new secrets, never the ones from your own computer.

3. Start it.

   ```sh
   docker compose up -d --build
   docker compose ps
   ```

4. Open `https://<your domain>`, make a link, and ask for a new password to test the email.

To update, get the new code and run step 3 again. Migrations run before the API starts. To handle reports:

```sh
docker compose exec api snip-moderate
docker compose exec api snip-moderate block CODE
```

### Backups

The database is saved to `deploy/backups` at start and then every day, and each file is kept for 14 days. A copy on the same server doesn't help when the server is lost, so copy that folder somewhere else too. The files belong to root. `sudo ./restore.sh backups/<file>` replaces the database with a backup. Try it once before you need it.

### Before you publish

- [ ] Choose the domain. Changing it later breaks shared links and printed QR codes.
- [ ] Read the privacy policy at `/privacy` and make sure it is right for you and your country. It is a draft, not legal advice. Its contact details come from `OPERATOR_NAME` and `CONTACT_EMAIL`.
- [ ] Decide who checks reports, and how often.
- [ ] Copy backups off the server, and restore one as a test.

For the App Store and Google Play:

- [ ] Let people delete their account in the app.
- [ ] Create your own Android signing key. See [mobile/README.md](mobile/README.md#build-it).
- [ ] Build with `--dart-define=SNIP_SERVER=https://<your domain>`.
