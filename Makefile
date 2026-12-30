# Run `make` to list the commands. CI runs `make check`, the same as you do.

REDOCLY_VERSION   := 2.99.0
PRISM_VERSION     := 5.16.0
OASDIFF_VERSION   := v1.46.0
GENERATOR_VERSION := v7.29.0
DART_VERSION      := 3.14.4
GITLEAKS_VERSION  := v8.30.1
LEFTHOOK_VERSION  := v2.3.3

SPEC    := openapi.yaml
REDOCLY := npx --yes @redocly/cli@$(REDOCLY_VERSION)
PRISM   := npx --yes @stoplight/prism-cli@$(PRISM_VERSION)

# Tools run in Docker as your user, so they never leave root-owned files behind.
CACHE       := $(CURDIR)/.cache
DOCKER_USER := docker run --rm --user $(shell id -u):$(shell id -g)
DOCKER_RUN  := $(DOCKER_USER) -v $(CURDIR):/src -w /src
DART        := $(DOCKER_USER) -v $(CACHE):/cache -e HOME=/cache -e PUB_CACHE=/cache/pub \
               -w /cache/dart dart:$(DART_VERSION) dart

# The last release: the highest version, because a tag on main is not always
# reachable from a feature branch.
RELEASED := $(shell git tag --list 'v*' --sort=-v:refname | head -n 1)

# The secret scan sees the repo at its real path, along with the shared git folder,
# so it also works in a git worktree. GIT_INDEX_FILE is the temporary index that
# `git commit -a` and `git commit <file>` use. Without these, gitleaks scans nothing
# and still passes.
GIT_COMMON := $(shell git rev-parse --path-format=absolute --git-common-dir)
GITLEAKS   := $(DOCKER_USER) -v $(CURDIR):$(CURDIR) \
              -v $(GIT_COMMON):$(GIT_COMMON) -w $(CURDIR) $(if $(GIT_INDEX_FILE),-e GIT_INDEX_FILE) \
              ghcr.io/gitleaks/gitleaks:$(GITLEAKS_VERSION)

.DEFAULT_GOAL := help
.PHONY: help setup lint breaking dart-check preview mock secrets secrets-staged check

help: ## List the commands
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

setup: ## Install the git hooks (run once after cloning; needs Go)
	GOBIN=$(CURDIR)/bin go install github.com/evilmartians/lefthook/v2@$(LEFTHOOK_VERSION)
	./bin/lefthook install

lint: ## Check the spec against the style rules
	$(REDOCLY) lint $(SPEC)

# Warnings fail too: a stricter pattern or a removed request field breaks old apps.
# oasdiff-severity.txt changes the checks that differ from our rules: apps read an
# unknown enum value as "unknown", but may rely on an optional response field.
breaking: | $(CACHE) ## Check for changes that would break apps on the last release
	@test -n "$(RELEASED)" || { echo "No release tag found: run git fetch --tags"; exit 1; }
	@echo "Comparing with $(RELEASED)"
	@git show $(RELEASED):openapi.yaml > $(CACHE)/released.yaml
	$(DOCKER_RUN) tufin/oasdiff:$(OASDIFF_VERSION) breaking .cache/released.yaml $(SPEC) \
	  --flatten-allof --fail-on WARN --severity-levels oasdiff-severity.txt \
	  --err-ignore oasdiff-exceptions.txt --warn-ignore oasdiff-exceptions.txt

# Warnings are allowed, because the generator leaves unused imports behind.
dart-check: | $(CACHE) ## Generate the Dart client and compile it
	@rm -rf $(CACHE)/dart && mkdir -p $(CACHE)/dart $(CACHE)/pub
	$(DOCKER_RUN) openapitools/openapi-generator-cli:$(GENERATOR_VERSION) generate \
	  -g dart-dio -i $(SPEC) -o .cache/dart \
	  --additional-properties=pubName=sangh_api,serializationLibrary=built_value,enumUnknownDefaultCase=true \
	  > $(CACHE)/generator.log 2>&1 || { cat $(CACHE)/generator.log; exit 1; }
	$(DART) pub get
	$(DART) run build_runner build
	$(DART) analyze --no-fatal-warnings lib

preview: | $(CACHE) ## Build the docs as one page, .cache/docs.html
	$(REDOCLY) build-docs $(SPEC) -o .cache/docs.html

mock: ## Run a mock API on http://localhost:4010
	$(PRISM) mock $(SPEC) --port 4010

secrets: ## Scan the git history for secrets
	$(GITLEAKS) git --no-banner --redact

secrets-staged: ## Scan staged changes for secrets (used by the git hook)
	$(GITLEAKS) git --staged --no-banner --redact

check: ## Run everything CI runs, in parallel
	@$(MAKE) --no-print-directory -j4 --output-sync=target lint breaking dart-check secrets

$(CACHE):
	@mkdir -p $@
