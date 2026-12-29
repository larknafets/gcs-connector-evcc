# syntax=docker/dockerfile:1
# go.mod is the source, the release workflow passes it in; this default is for a build by hand.
ARG GO_VERSION=1.27
FROM --platform=$BUILDPLATFORM golang:${GO_VERSION} AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -trimpath -ldflags="-s -w" -o /out/gcs-connector ./cmd/gcs-connector

FROM gcr.io/distroless/static-debian12:nonroot
USER nonroot:nonroot
WORKDIR /config
COPY --from=builder /out/gcs-connector /gcs-connector
ENTRYPOINT ["/gcs-connector"]
