# prometheus-noderings-sd

Prometheus service discovery for NodeRings (HTTP SD and file SD).

## Commands

- `make check`: full gate (lint, `go mod tidy -diff`, `go test -race ./...`). Run before finishing.
- `make lint`: golangci-lint v2.16.0. Format problems are lint findings.
- `make fmt`: fix formatting (gofumpt, goimports).
- One package: `golangci-lint run ./internal/discovery` and `go test -race ./internal/discovery`
- `make hooks`: enable the pre-push lint hook (once per clone).

`make e2e` reads from the real NodeRings API and needs `NODERINGS_TOKEN`. Do not run it unless asked.

## Layout

- No generated Go code.
- Labels start with `__meta_noderings_`, use snake_case and are listed in the README. Never rename
  or remove a label in a minor release: users' relabel rules depend on them.

## Rules

- Never silence a check (nolint, eslint-disable, noqa, type: ignore, `as any`, rubocop:disable) to get
  green. Fix the cause. A suppression needs the specific rule name and a reason, for example
  `//nolint:gosec // G404: retry jitter needs no cryptographic randomness`.
