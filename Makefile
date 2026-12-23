# golangci-lint version; CI pins the same one in .github/workflows/ci.yml.
GOLANGCI_LINT_VERSION ?= 2.16.0
VERSION  ?= $(or $(patsubst v%,%,$(shell git describe --tags --always --dirty 2>/dev/null)),dev)
REVISION ?= $(or $(shell git rev-parse --verify -q HEAD 2>/dev/null),unknown)
BRANCH   ?= $(or $(shell git symbolic-ref --short -q HEAD 2>/dev/null),unknown)
IMAGE    ?= ghcr.io/noderings/prometheus-noderings-sd
PKG      := github.com/prometheus/common/version
LDFLAGS  := -s -w -X $(PKG).Version=$(VERSION) -X $(PKG).Revision=$(REVISION) \
            -X $(PKG).Branch=$(BRANCH) -X $(PKG).BuildUser=$(or $(USER),unknown)@$(shell hostname) \
            -X $(PKG).BuildDate=$(shell date -u +%Y%m%d-%H:%M:%S)

.PHONY: build test lint image e2e check fmt tidy-check hooks golangci-version

build:
	CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -o bin/prometheus-noderings-sd ./cmd/prometheus-noderings-sd

test:
	go test -race ./...

# Lint and format check.
lint: golangci-version
	golangci-lint run

# Full local gate, the same commands CI runs.
check: lint tidy-check test

# Rewrites files with gofumpt and goimports.
fmt: golangci-version
	golangci-lint fmt

tidy-check:
	go mod tidy -diff

image:
	docker build --build-arg VERSION=$(VERSION) --build-arg REVISION=$(REVISION) -t $(IMAGE):$(VERSION) .

# Runs the binary and a real Prometheus against the live API. Needs NODERINGS_TOKEN.
e2e: build
	hack/e2e.sh

# Run once per clone: lint before every push.
hooks:
	git config core.hooksPath .githooks

golangci-version:
	@v=$$(golangci-lint version --short 2>/dev/null) || { echo "golangci-lint is not installed; install v$(GOLANGCI_LINT_VERSION): https://golangci-lint.run/docs/welcome/install/"; exit 1; }; \
	[ "$$v" = "$(GOLANGCI_LINT_VERSION)" ] || { echo "golangci-lint v$(GOLANGCI_LINT_VERSION) is required (the version CI runs), found v$$v"; exit 1; }
