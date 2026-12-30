## 👋 Welcome to go 🚀

A Docker image that ships the **latest stable Go toolchain** (fetched from
`go.dev` at build time) together with a complete set of tools for building,
testing, linting, debugging, and releasing Go projects. The image is based on
Alpine and produces fully static binaries by default (`CGO_ENABLED=0`); the
CGO build-deps (`gcc`, `musl-dev`, `openssl-dev`, etc.) are still present so
you can opt in per build.

---

## Install my system scripts

```shell
 sudo bash -c "$(curl -q -LSsf "https://github.com/systemmgr/installer/raw/main/install.sh")"
 sudo systemmgr --config && sudo systemmgr install scripts
```

## Automatic install/update

```shell
dockermgr update os go
```

---

## 📦 Pull

```shell
docker pull casjaysdev/go:latest
```

---

## 🐳 Docker

### Go workflow

The image has no default command: with no arguments the container stays
running and does not build anything. Mount your project at `/app` and call
`go-workflow`:

```
go mod tidy  →  gofmt -w .  →  go vet ./...  →  govulncheck ./...  →  go test ./...  →  go build ./...
```

```shell
docker run --rm -v "$PWD:/app" casjaysdev/go:latest go-workflow
```

The workflow stops at the first failing step, prints
`❌ FAILED: <step> (exit <code>)` and exits with that code. `gofmt -w .`
rewrites your source files.

### Production mode

Set `GO_MODE=prod` to strip binaries for release: `-trimpath` removes all
local file system paths; `-ldflags=-s -w` strips the symbol table and DWARF
debug info. Applied to `go build` only — `go test` is unaffected so stack
traces stay readable.

```shell
docker run --rm -v "$PWD:/app" -e GO_MODE=prod casjaysdev/go:latest go-workflow
```

`GO_MODE=production` is also accepted. `MODE` is an alias for `GO_MODE`.
`GO_PROD=1` is a legacy alias that still works when `GO_MODE` is not set.

### One-shot commands

Pass any command and it runs directly:

```shell
# run tests only
docker run --rm -v "$PWD:/app" casjaysdev/go:latest go test -v ./...

# lint (add --timeout for cold caches)
docker run --rm -v "$PWD:/app" casjaysdev/go:latest golangci-lint run --timeout=5m ./...

# cross-compile for arm64
docker run --rm -v "$PWD:/app" \
  -e GOOS=linux -e GOARCH=arm64 \
  casjaysdev/go:latest go build -o app-arm64 ./...

# interactive shell
docker run --rm -it -v "$PWD:/app" casjaysdev/go:latest bash

# sh -c for compound commands
docker run --rm -v "$PWD:/app" casjaysdev/go:latest sh -c 'go vet ./... && staticcheck ./...'
```

### Long-running container

```shell
docker run -d \
  --restart always \
  --name casjaysdev-go \
  --hostname go \
  -e TZ=${TIMEZONE:-America/New_York} \
  -v go-state:/usr/local/share/go \
  -v "$PWD:/app" \
  casjaysdev/go:latest \
  tail null

# exec into it
docker exec -it casjaysdev-go bash
docker exec casjaysdev-go go test ./...
docker exec casjaysdev-go golangci-lint run --timeout=5m
docker exec casjaysdev-go goreleaser release --snapshot --clean
```

### docker-compose

```yaml
services:
  go:
    image: casjaysdev/go:latest
    container_name: casjaysdev-go
    hostname: go
    command: tail null
    environment:
      - TZ=America/New_York
    volumes:
      - go-state:/usr/local/share/go
      - .:/app
    restart: always

volumes:
  go-state:
```

---

## 🚦 Exit status and output

- A command passed to the container runs with `exec`, so its exit status is
  the container's.
- Startup is quiet (`ENTRYPOINT_MESSAGE=no`), so captured output holds only
  what your command prints.
- Services stream errors only (`ENTRYPOINT_STREAM_LOGS=errors`).

---

## 🔧 Included tools

### Display (virtual, for GUI tests)

| Tool | Purpose |
|------|---------|
| `Xvfb` | Virtual X11 server |
| `xdotool` | Drive and resize X11 windows |
| `magick import` | Capture the X11 screen (ImageMagick) |
| `sway` | Wayland compositor, run headless (needs `--cap-add SYS_NICE` where it carries a file capability) |
| `grim` | Capture the Wayland screen |
| Mesa | Software OpenGL and Vulkan rendering |

### Shell

| Tool | Purpose |
|------|---------|
| `bash` | Shell; also `/bin/sh` |
| `shfmt` | Shell script formatter |
| `shellcheck` | Shell script linter |
| `actionlint` | GitHub Actions workflow linter |
| `markdownlint-cli2` | Markdown linter |
| `jq` | JSON processor |
| `yq` | YAML and JSON processor |

### Go distribution

| Binary | Purpose |
|--------|---------|
| `go` | Go compiler and toolchain |
| `gofmt` | Standard formatter (bundled with Go) |

### Linting & static analysis

| Tool | Purpose |
|------|---------|
| `golangci-lint` | Meta-linter — runs 50+ analysers in one pass |
| `staticcheck` | Advanced static analyser (SA, QF, ST, S1 checks) |
| `govulncheck` | Vulnerability scanner against the Go vuln DB |

### Formatting & imports

| Tool | Purpose |
|------|---------|
| `goimports` | `gofmt` + automatic import grouping |
| `gofumpt` | Stricter formatter used by many golangci-lint configs |

### Testing & benchmarking

| Tool | Purpose |
|------|---------|
| `gotestsum` | Structured test runner — JUnit/JSON export, better output |
| `benchstat` | Statistically sound comparison of `go test -bench` runs |

### Debugging & diagnostics

| Tool | Purpose |
|------|---------|
| `dlv` | Delve — full Go source-level debugger |
| `gops` | Live process diagnostics — stacks, GC, process list |

### Code generation

| Tool | Purpose |
|------|---------|
| `stringer` | Generates `String()` for iota-based types |
| `wire` | Compile-time dependency injection code generator |
| `mockgen` | Interface mock generator (Uber fork of `golang/mock`) |

### Protobuf & gRPC

| Tool | Purpose |
|------|---------|
| `protoc` | Protocol Buffers compiler (system package) |
| `protoc-gen-go` | Protobuf Go code generator |
| `protoc-gen-go-grpc` | gRPC Go code generator |
| `buf` | Modern protobuf toolchain — lint, format, breaking-change detection |

### DB migrations

| Tool | Purpose |
|------|---------|
| `goose` | Go-native migration runner — supports Go and SQL migrations |

### Release & dev loop

| Tool | Purpose |
|------|---------|
| `goreleaser` | Cross-compile, sign, publish, and push container images |
| `ko` | Build Go container images without a Dockerfile |
| `air` | Live-reload dev server for iterative development |

### License & SBOM

| Tool | Purpose |
|------|---------|
| `go-licenses` | Scan all dependencies and report their licenses |
| `cyclonedx-gomod` | Generate a CycloneDX SBOM from a Go module |

### Language server

| Tool | Purpose |
|------|---------|
| `gopls` | Official Go language server — editor integration |

---

## ⚙️ Environment variables

### Go and `go-workflow`

| Variable | Default | Purpose |
|----------|---------|---------|
| `GOPATH` | `/usr/local/share/go` | Module cache, build cache and workspace |
| `GOBIN` | `/usr/local/bin` | Destination for `go install` binaries |
| `GOCACHE` | `/usr/local/share/go/cache` | Build cache (inside `GOPATH`) |
| `GOWORKDIR` | *(current directory)* | Override the working directory used by `go-workflow` |
| `GOOS` | *(host OS)* | Target OS for cross-compilation — e.g. `linux`, `darwin`, `windows` |
| `GOARCH` | *(host arch)* | Target architecture — e.g. `amd64`, `arm64` |
| `CGO_ENABLED` | `0` | Static builds by default — override per build |
| `GOTOOLCHAIN` | `auto` | Auto-fetch the Go version declared in `go.mod` |
| `GOFLAGS` | `-buildvcs=false` | Suppress VCS stamp errors on mounted projects |
| `GOPROXY` | `https://proxy.golang.org,direct` | Module proxy — override for private registries |
| `GOTELEMETRY` | `off` | Disable Go 1.23+ telemetry |
| `GO_MODE` | `development` | Build mode: `prod`/`production` or `dev`/`devel`/`development` |
| `MODE` | *(unset)* | Alias for `GO_MODE` — `GO_MODE` takes precedence when both are set |
| `GO_PROD` | *(unset)* | Legacy alias — `GO_PROD=1` equals `GO_MODE=prod`; superseded by `GO_MODE` |

Opt into CGO per build without changing the image:

```shell
docker run --rm -v "$PWD:/app" \
  -e CGO_ENABLED=1 \
  casjaysdev/go:latest \
  go build ./...
```

Override the module proxy for a private registry:

```shell
docker run --rm -v "$PWD:/app" \
  -e GOPROXY=https://goproxy.corp.internal,direct \
  casjaysdev/go:latest go-workflow
```

---

### Container runtime

| Variable | Default | Purpose |
|----------|---------|---------|
| `TZ` / `TIMEZONE` | `America/New_York` | Time zone |
| `LANG` | `en_US.UTF-8` | Locale; `LC_ALL` follows it |
| `ENTRYPOINT_MESSAGE` | `no` | `yes` prints the startup messages |
| `ENTRYPOINT_STREAM_LOGS` | `errors` | `errors`: service stderr reaches the container log; `all`: stdout and stderr; `yes`: the monitor follows `/data/logs/*/*.log`; `no`: nothing |
| `DEBUGGER` | *(unset)* | `on` traces the entrypoint, as does a `/config/.debug` file |
| `DEBUGGER_OPTIONS` | *(unset)* | Extra `set` flags used while debugging |
| `HEALTH_ENABLED` | `no` | Healthcheck switch |
| `ENV_CONTAINER_NAME` | `go` | Name used in messages |
| `CUSTOM_DNS` | *(unset)* | `yes` keeps your `/etc/resolv.conf` |
| `DOCKER_HOST` | `unix://var/run/docker.sock` | Docker endpoint |
| `BACKUP_DIR` | `/data/backups` | Target of the `backup` command |
| `BACKUP_MAX_DAYS` | *(unset)* | Days of backups to keep |
| `BACKUP_RUN_CRON` | *(unset)* | Hours between repeated backups |

Set the host name with `--hostname`, not with `-e`. For a persistent
override, put `export` lines in `/config/env/*.sh`; those files are read
last and win.

### Services

The image ships no service. These apply to `init.d` scripts you add to an
image built from it.

| Variable | Default | Purpose |
|----------|---------|---------|
| `PUID`, `PGID` | *(unset)* | User and group a service runs as |
| `START_SERVICES` | `yes` | Set to `no` once the PID file exists |
| `CONTAINER_INIT` | `no` | `yes` initializes without running services |
| `{APPNAME}_ENABLED` | `yes` | Any other value disables that service |
| `ENTRYPOINT_STOP_SERVICES` | `no` | `yes` stops services cleanly on container stop or failed start |
| `ENTRYPOINT_EXIT_ON_SERVICE_EXIT` | `no` | `yes` stops the container when a daemon exits |
| `ENTRYPOINT_STOP_TIMEOUT` | `8` | Seconds to wait for services to stop |
| `EXIT_ON_SERVICE_FAILURE` | `true` | Exit when two or more services fail to start |
| `SERVICE_MONITOR_INTERVAL` | `60` | Seconds between process checks |
| `SERVICE_FAILURE_THRESHOLD` | `3` | Missing processes that end the container |

The image also sets `PHP_INI_DIR`, `PHP_BIN_DIR` and the `*_CONFIG_FILE`
variables to `none`, which skips detection of software it does not contain,
and `SERVICE_USES_PID=no`.

### Build time

| Name | Kind | Purpose |
|------|------|---------|
| `GITHUB_TOKEN` | build secret (`id=github_token`) | Optional; raises the GitHub API rate limit |

---

## 🗂️ PATH

`go`, `gofmt` and the baked tools are reachable from `/usr/local/bin`.
Login shells and `docker exec` also search `/usr/local/go/bin` and
`$GOPATH/bin`; a command started through the entrypoint does not search
`$GOPATH/bin`. Baked tools come before anything in `$GOPATH/bin`.

---

## 💾 Persistence

Go state lives at **`/usr/local/share/go`**. The image declares no `VOLUME`;
mount a named volume to persist the module cache, build cache, and any `go install`-ed tools
across container rebuilds:

```shell
# named volume (recommended)
docker run -v go-state:/usr/local/share/go ...

# share with the host's own Go workspace
docker run -v ~/go:/usr/local/share/go ...
```

---

## 🌐 Cross-compile

With `CGO_ENABLED=0` (the default) the Go toolchain cross-compiles pure-Go
binaries with no extra setup:

```shell
docker run --rm -v "$PWD:/app" -e GOOS=linux   -e GOARCH=arm64  casjaysdev/go:latest go build -o app-linux-arm64   ./...
docker run --rm -v "$PWD:/app" -e GOOS=darwin  -e GOARCH=arm64  casjaysdev/go:latest go build -o app-darwin-arm64  ./...
docker run --rm -v "$PWD:/app" -e GOOS=windows -e GOARCH=amd64  casjaysdev/go:latest go build -o app-windows.exe   ./...
docker run --rm -v "$PWD:/app" -e GOOS=freebsd -e GOARCH=amd64  casjaysdev/go:latest go build -o app-freebsd-amd64 ./...
```

Run `docker run --rm casjaysdev/go:latest go tool dist list` for the full
~50-target matrix. `goreleaser` is pre-installed to orchestrate multi-platform
release builds.

---

## Get source files

```shell
dockermgr download src os go
```

## Build container

```shell
git clone "https://github.com/dockersrc/go" "$HOME/Projects/github/dockersrc/go"
cd "$HOME/Projects/github/dockersrc/go" && buildx all
```

---

## 📄 License

See [LICENSE.md](LICENSE.md)

---

## Authors

🤖 casjay: [Github](https://github.com/casjay) 🤖  
⛵ casjaysdev: [Github](https://github.com/dockersrc) [Docker](https://hub.docker.com/u/casjaysdev) ⛵
