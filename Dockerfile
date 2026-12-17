# BUILD BIN

FROM golang:1.26 as app-builder

# Build the app binary in /app
WORKDIR /app

# Install go modules
COPY go.* ./
COPY . ./

RUN go mod download
RUN go mod verify

ARG VERSION
# TARGETARCH is set automatically by buildx for the target platform
# ("amd64" for linux/amd64, "arm64" for linux/arm64). When invoking
# `docker build` directly without buildx, pass --build-arg
# TARGETARCH=amd64 (or arm64) explicitly.
ARG TARGETARCH

# Build binary
RUN CGO_ENABLED=1 GOOS=linux GOARCH=$TARGETARCH go build -o bin -ldflags="-X github.com/onflow/flow-evm-gateway/api.Version=$VERSION" -trimpath cmd/main.go
RUN chmod a+x bin

# RUN APP

FROM debian:latest

WORKDIR /flow-evm-gateway

RUN apt-get update && apt-get install ca-certificates -y

COPY --from=app-builder /app/bin /flow-evm-gateway/app

EXPOSE 8545

ENTRYPOINT ["/flow-evm-gateway/app", "run"]
