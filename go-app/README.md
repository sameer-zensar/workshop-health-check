# go-app

Minimal Go module: prints a hello message and exports it to `hello.pdf` using [maroto v2](https://github.com/johnfercher/maroto).

## Install

```sh
go mod download
```

If that fails with `unexpected EOF` on a module zip (the Go proxy's copy
of the zip is truncated), download modules straight from their source repos instead:

```sh
GOPROXY=direct go mod download
```

Checksums are still verified against `go.sum`. Run `go mod verify` to confirm.

## Run and check

```sh
go run .
gofmt -l .      # lists unformatted files (gofmt -w . to fix)
go vet ./...
```
