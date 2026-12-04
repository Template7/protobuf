.PHONY: generate lint breaking check

# tool versions (keep in sync with .github/workflows/test.yaml)
BUF = go run github.com/bufbuild/buf/cmd/buf@v1.76.0

# regenerate gen/ from proto/
generate:
	$(BUF) format -w
	$(BUF) generate

lint:
	$(BUF) build
	$(BUF) format --diff --exit-code

# compare with main on GitHub: field and enum numbers, and names, must not change
# (main before v0.2.0 still holds google/api files buf can't build; they're skipped)
breaking:
	$(BUF) breaking --against 'https://github.com/Template7/protobuf.git#branch=main' --exclude-path proto/google

# everything CI runs
check: lint breaking
	go build ./... && go vet ./...
