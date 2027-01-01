# One static Go binary with its pages embedded.

FROM golang:1.27-alpine AS build
WORKDIR /src

# Modules first, so a source-only change doesn't fetch them again. The * is for a
# project with no dependencies, which has no go.sum.
COPY go.mod go.sum* ./
RUN go mod download

COPY . .
ARG VERSION=dev
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.version=${VERSION}" \
    -o /out/APPNAME ./cmd/APPNAME

FROM alpine:3.21
# Certificates for outgoing HTTPS, and time zones.
RUN apk add --no-cache ca-certificates tzdata
COPY --from=build /out/APPNAME /usr/local/bin/APPNAME
COPY config.toml /etc/APPNAME.toml

EXPOSE 8080
ENTRYPOINT ["APPNAME"]
CMD ["-config", "/etc/APPNAME.toml", "-data", "/data"]
