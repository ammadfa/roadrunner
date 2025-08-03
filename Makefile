VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")
BUILD_TIME ?= $(shell date -u '+%Y-%m-%d_%H:%M:%S')
LDFLAGS = -s -w -X 'github.com/roadrunner-server/roadrunner/v2025/internal/meta.version=$(VERSION)' -X 'github.com/roadrunner-server/roadrunner/v2025/internal/meta.buildTime=$(BUILD_TIME)'

.PHONY: test build debug version clean

test:
	go test -v -race ./...

build:
	CGO_ENABLED=0 go build -trimpath -ldflags "$(LDFLAGS)" -o rr cmd/rr/main.go

# Build with debug information (larger binary but includes debug symbols)
build-debug:
	CGO_ENABLED=0 go build -trimpath -ldflags "-X 'github.com/roadrunner-server/roadrunner/v2025/internal/meta.version=$(VERSION)' -X 'github.com/roadrunner-server/roadrunner/v2025/internal/meta.buildTime=$(BUILD_TIME)'" -o rr cmd/rr/main.go

debug:
	dlv debug cmd/rr/main.go -- serve -c .rr-sample-bench-http.yaml

version:
	@echo "Version: $(VERSION)"
	@echo "Build Time: $(BUILD_TIME)"

clean:
	rm -f rr
