// Not a real module, and never built. The clones in here may contain Go files,
// and without this they'd become part of APPNAME: `go vet ./...` and
// `go test ./...` would try to build them. A go.mod makes this folder a separate
// module, which ./... leaves out. It is committed, so a fresh checkout is
// protected before any clone exists.
module references

go 1.26
