
# ---------- Stage 1: build the Go binary ----------
FROM golang:1.25.1 AS builder

WORKDIR /app

# Download dependencies first (cached unless go.mod/go.sum change)
COPY go.mod go.sum ./
RUN go mod download

# Copy the source and build a static binary from main.go in this folder
COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags="-s -w" -o /app/muchtodo-api .

# ---------- Stage 2: distroless runtime (no shell, no package manager) ----------
FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /app
COPY --from=builder /app/muchtodo-api /app/muchtodo-api

EXPOSE 8080

# 65532 is the distroless "nonroot" user. Written as a number so
# Kubernetes' runAsNonRoot check can confirm it is not root.
USER 65532:65532

ENTRYPOINT ["/app/muchtodo-api"]
