.PHONY: build install history test test-race fmt lint docker-worker docker-worker-variants

GIT_COMMIT ?= $(shell git rev-parse HEAD 2>/dev/null)
VERSION    ?= $(shell git describe --tags --exact-match 2>/dev/null)
BUILD_TIME ?= $(shell date -u +%Y-%m-%dT%H:%M:%SZ)
BUILDINFO  := github.com/mhersson/contextmatrix-chat/internal/buildinfo
LDFLAGS    := -X $(BUILDINFO).version=$(VERSION) -X $(BUILDINFO).commit=$(GIT_COMMIT) -X $(BUILDINFO).buildTime=$(BUILD_TIME)
HISTORY    := internal/buildinfo/history/merges.log

# Pinned worker toolchain versions. Override on the command line
# if a newer version has been vetted, e.g.
#   make docker-worker GO_VERSION=1.27.6
# These values are passed into the Dockerfile as --build-args so the build is
# reproducible from CI and local shells alike, except GOVULNCHECK_VERSION,
# which CI reads directly.
GO_VERSION            ?= 1.27.5
GO_SHA256_AMD64       ?= 174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
GO_SHA256_ARM64       ?= 6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb
NODE_VERSION          ?= 26.12.1
NODE_SHA256_AMD64     ?= 0fd1eb7770598f52a21995edf6ed35fc690400fa437c2386af329519e9143132
NODE_SHA256_ARM64     ?= a6c01af459dd8972ab3fb08ee5da81244d26ba8c4944a62d5bbba8c597ae154f
NODE_LTS_VERSION      ?= 24.22.1
NODE_LTS_SHA256_AMD64 ?= eb6728e77c576a35162c122c45ccadf224d89ff00abc8dae46cc2897c6002d7c
NODE_LTS_SHA256_ARM64 ?= 33c37be234ba8bee041961047b19160f4d7d0f164e8e246f78bdd10feff148b3
NPM_VERSION           ?= 12.2.3
GOLANGCI_LINT_VERSION ?= v2.14.0
GOFUMPT_VERSION       ?= v0.12.0
GOVULNCHECK_VERSION   ?= v1.9.0
RUST_VERSION          ?= 1.99.0
RUSTUP_VERSION        ?= 1.29.1
RUSTUP_SHA256_AMD64   ?= dda7234360b7f578ca8b0ddcb80145646fa61a67c1720a5abc7051b35c9fcb71
RUSTUP_SHA256_ARM64   ?= 15f6e4ce9f583b929c996c91562bad6d4454f3281de858b02cdfdef615fac433
PYTHON_VERSION        ?= 3.14.9
PIP_VERSION           ?= 26.3.1
TY_VERSION            ?= 0.0.84
RUFF_VERSION          ?= 0.16.10
YARN_VERSION          ?= 1.22.22
MAVEN_VERSION         ?= 3.9.16
MAVEN_SHA512          ?= 831a8591fe20c8243b1dbe7d71e3244f31d1665b0804b2e825e38cbbe5ce0cafb8338851f90780735568773e0a6cd07bbec107cda0b896b008b861075358b6f6
YQ_VERSION            ?= 4.54.3
YQ_SHA256_AMD64       ?= 129534601871538efe0ba4c5e62a34fb1d5f469bcb975c4fddeb467d82974973
YQ_SHA256_ARM64       ?= 89f69310b61b68d1245065a1241d1fc843f7a36cd6103ffd77ad987613bd1b67
TASK_VERSION          ?= 3.55.0
TASK_SHA256_AMD64     ?= 82ed42072d958476ee5da1619366bcc6bff06cc567eb1403e83be3b03a21dd03
TASK_SHA256_ARM64     ?= 6dadcfe592c04b1ac4cbb3175cf4388a61e01359ce699164a2ddf441a50d36db
GH_VERSION            ?= 2.107.0
GH_SHA256_AMD64       ?= 3ff57ee1d323cf8ccb836f8fa4e59b9490aec0ebf596478e90f2ddd796bbb270
GH_SHA256_ARM64       ?= 2aa49071b5cc4665ae6f3af7d513f874fa9a648daf0aa4107f0630444ffbca1f
CLAUDE_CODE_VERSION       ?= 2.1.322
CLAUDE_CODE_SHA512_AMD64  ?= d03a1a3405cb58261820669c85604291352c4bc74e3a0be4e11d9f14a76b2de8cef579514f069650c0fd38d7439afd1cb1da70c63e2a2d437acd631a1b64b3ea
CLAUDE_CODE_SHA512_ARM64  ?= 618369d68a7ced659c04413a8c2d6778e8cc0cf767e08cbe9141f215c2351ac2e5e08c07ec48d997054a729b19a956c4d085c415a3a5766c8e1c2d72de3d7c02

# Build args shared by every worker-image target.
WORKER_BUILD_ARGS = \
	--build-arg GO_VERSION=$(GO_VERSION) \
	--build-arg GO_SHA256_AMD64=$(GO_SHA256_AMD64) \
	--build-arg GO_SHA256_ARM64=$(GO_SHA256_ARM64) \
	--build-arg NODE_VERSION=$(NODE_VERSION) \
	--build-arg NODE_SHA256_AMD64=$(NODE_SHA256_AMD64) \
	--build-arg NODE_SHA256_ARM64=$(NODE_SHA256_ARM64) \
	--build-arg NODE_LTS_VERSION=$(NODE_LTS_VERSION) \
	--build-arg NODE_LTS_SHA256_AMD64=$(NODE_LTS_SHA256_AMD64) \
	--build-arg NODE_LTS_SHA256_ARM64=$(NODE_LTS_SHA256_ARM64) \
	--build-arg NPM_VERSION=$(NPM_VERSION) \
	--build-arg GOLANGCI_LINT_VERSION=$(GOLANGCI_LINT_VERSION) \
	--build-arg GOFUMPT_VERSION=$(GOFUMPT_VERSION) \
	--build-arg RUST_VERSION=$(RUST_VERSION) \
	--build-arg RUSTUP_VERSION=$(RUSTUP_VERSION) \
	--build-arg RUSTUP_SHA256_AMD64=$(RUSTUP_SHA256_AMD64) \
	--build-arg RUSTUP_SHA256_ARM64=$(RUSTUP_SHA256_ARM64) \
	--build-arg PYTHON_VERSION=$(PYTHON_VERSION) \
	--build-arg PIP_VERSION=$(PIP_VERSION) \
	--build-arg TY_VERSION=$(TY_VERSION) \
	--build-arg RUFF_VERSION=$(RUFF_VERSION) \
	--build-arg YARN_VERSION=$(YARN_VERSION) \
	--build-arg MAVEN_VERSION=$(MAVEN_VERSION) \
	--build-arg MAVEN_SHA512=$(MAVEN_SHA512) \
	--build-arg YQ_VERSION=$(YQ_VERSION) \
	--build-arg YQ_SHA256_AMD64=$(YQ_SHA256_AMD64) \
	--build-arg YQ_SHA256_ARM64=$(YQ_SHA256_ARM64) \
	--build-arg TASK_VERSION=$(TASK_VERSION) \
	--build-arg TASK_SHA256_AMD64=$(TASK_SHA256_AMD64) \
	--build-arg TASK_SHA256_ARM64=$(TASK_SHA256_ARM64) \
	--build-arg GH_VERSION=$(GH_VERSION) \
	--build-arg GH_SHA256_AMD64=$(GH_SHA256_AMD64) \
	--build-arg GH_SHA256_ARM64=$(GH_SHA256_ARM64) \
	--build-arg CLAUDE_CODE_VERSION=$(CLAUDE_CODE_VERSION) \
	--build-arg CLAUDE_CODE_SHA512_AMD64=$(CLAUDE_CODE_SHA512_AMD64) \
	--build-arg CLAUDE_CODE_SHA512_ARM64=$(CLAUDE_CODE_SHA512_ARM64)

WORKER_LABELS = --label org.opencontainers.image.revision=$(GIT_COMMIT)

history:
	git log --no-show-signature --first-parent --merges -n 100 --format=%cI%x1f%s%x1f%b%x1e > $(HISTORY) 2>/dev/null || : > $(HISTORY)
build: history
	go build ./...
	go build -trimpath -ldflags "$(LDFLAGS)" -o contextmatrix-chat ./cmd/contextmatrix-chat
install: history
	go install -ldflags "$(LDFLAGS)" ./cmd/contextmatrix-chat
test:
	go test ./...
test-race:
	CGO_ENABLED=1 go test -race ./...
fmt:
	gofumpt -w ./cmd ./internal
lint:
	golangci-lint run
docker-worker: ## Build the default (full) worker image
	docker build \
		-f docker/Dockerfile.worker \
		--target full \
		$(WORKER_BUILD_ARGS) \
		$(WORKER_LABELS) \
		-t contextmatrix-chat-worker:dev \
		.
docker-worker-variants: ## Build the slim worker variants (go-node, python, rust, jvm-node)
	for target in go-node python rust jvm-node; do \
		docker build \
			-f docker/Dockerfile.worker \
			--target $$target \
			$(WORKER_BUILD_ARGS) \
			$(WORKER_LABELS) \
			-t contextmatrix-chat-worker:$$target \
			. || exit 1; \
	done
