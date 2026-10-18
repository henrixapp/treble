# Stage 1: Build the Go binary and grpc-health-probe
FROM golang:1.26-alpine AS builder

WORKDIR /build

# Install git and ca-certificates for fetching dependencies
RUN apk add --no-cache git ca-certificates

# Cache dependencies
COPY go.mod go.sum ./
RUN go mod download

# Build statically linked grpc-health-probe
RUN CGO_ENABLED=0 go install github.com/grpc-ecosystem/grpc-health-probe@latest

# Copy source tree
COPY . .

# Build statically linked game server binary
ARG VERSION=v0.1.0-dev
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w -X main.Version=${VERSION}" \
    -o /build/treble-game-server \
    ./cmd/server

# Stage 2: Minimal runtime image
FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata && \
    mkdir -p /data

# Copy binaries from builder
COPY --from=builder /build/treble-game-server /usr/local/bin/treble-game-server
COPY --from=builder /go/bin/grpc-health-probe /usr/local/bin/grpc-health-probe

# Default runtime configuration
ENV PORT=50052 \
    HTTP_PORT=8080 \
    DB_PATH=/data/treble_game.db \
    JWT_SECRET=treble-game-server-secret-key-change-in-prod \
    GRACE_WINDOW_SEC=60

VOLUME ["/data"]
EXPOSE 50052 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD ["grpc-health-probe", "-addr=127.0.0.1:50052"]

ENTRYPOINT ["/usr/local/bin/treble-game-server"]
