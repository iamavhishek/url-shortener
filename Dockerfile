# syntax=docker/dockerfile:1

FROM oven/bun:1.5-alpine AS web
WORKDIR /src
COPY web/package.json web/bun.lock ./
RUN bun install --frozen-lockfile
COPY web/ ./
ARG VITE_OPERATOR_NAME
ARG VITE_CONTACT_EMAIL
ENV VITE_OPERATOR_NAME=${VITE_OPERATOR_NAME} \
	VITE_CONTACT_EMAIL=${VITE_CONTACT_EMAIL}
RUN bun run build

FROM golang:1.26-alpine AS go
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/snip-api ./cmd/api \
	&& CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/snip-migrate ./cmd/migrator \
	&& CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/snip-moderate ./cmd/moderate

FROM alpine:3 AS geo
RUN apk add --no-cache curl grep
WORKDIR /src
COPY scripts/geo.sh scripts/geo.sh
# The script makes a private file, and the app runs as another user.
RUN sh scripts/geo.sh && chmod 644 data/country.mmdb

FROM alpine:3 AS final
RUN apk add --no-cache ca-certificates \
	&& addgroup -S -g 10001 snip \
	&& adduser -S -D -H -u 10001 -G snip snip
WORKDIR /app
COPY --from=go /out/snip-api /usr/local/bin/snip-api
COPY --from=go /out/snip-migrate /usr/local/bin/snip-migrate
COPY --from=go /out/snip-moderate /usr/local/bin/snip-moderate
COPY --from=web /src/dist /app/web/dist
COPY --from=geo /src/data/country.mmdb /app/data/country.mmdb
USER snip
EXPOSE 8080
CMD ["snip-api"]
