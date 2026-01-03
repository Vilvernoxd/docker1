# syntax=docker/dockerfile:1.7

FROM golang:1.22-alpine AS build

WORKDIR /workspace

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download

COPY . .

RUN --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 go test ./...

RUN --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/tracker .

FROM alpine:3.20

RUN apk add --no-cache ca-certificates \
 && adduser -D -H -u 10001 app

WORKDIR /app

COPY --from=build /out/tracker /app/tracker
COPY tracker.db /app/tracker.db

RUN chown -R app:app /app
USER app

ENTRYPOINT ["./tracker"]
