# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The OpenAPI 3.0 contract for the Sangh API. `openapi.yaml` is the only source file. The human-readable design is `../docs/api-specification.md` in the parent workspace (not in this repo); when the two disagree, ask which one should change.

- `make check` must pass before a commit; CI runs the same. `make setup` installs the git hooks. One check alone: `make lint`, `make breaking`, `make dart-check` or `make secrets`.
- Branch from `staging` and open pull requests into it (squash merge). `staging` → `main` is a release and takes a merge commit. Conventional Commits.
- Every release bumps `info.version` and is tagged `v<version>` on `main`; CI fails if they differ.
- Keep oapi-codegen (Go, Fiber strict server) and openapi-generator (Dart) able to read the file: OpenAPI 3.0.3, no 3.1-only features, every operation has an `operationId`.
- Flat, named schemas: no `allOf`, `oneOf` or `anyOf`, and no inline request or response bodies. Every response with a body has an example.
- Request schemas set `additionalProperties: false` and never use `nullable`, because the Dart client cannot send null; response schemas never do, because they must be able to gain fields.
- Every endpoint can return 426 except `/healthz` and `/app-config`.
- `make breaking` compares with the latest release tag. A planned breaking change goes in `oasdiff-exceptions.txt` with its reason. `oasdiff-severity.txt` holds the checks whose severity differs from the default. `.redocly.lint-ignore.yaml` lists the deliberate lint exceptions.
- Name a group change waiting on a vote or notice a "proposal", never a "decision".
- Every error response uses `#/components/schemas/Error`.
