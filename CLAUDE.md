# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The OpenAPI 3.0 contract for the Sangh API. `openapi.yaml` is the only source file. The human-readable design is `../docs/api-specification.md` in the parent workspace (not in this repo); when the two disagree, ask which one should change.

- `make lint` must pass before a commit. `.redocly.lint-ignore.yaml` lists the deliberate exceptions.
- Every release bumps `info.version` and is tagged `v<version>`; CI fails if they differ.
- Keep oapi-codegen (Go, Fiber strict server) and openapi-generator (Dart) able to read the file: OpenAPI 3.0.3, no 3.1-only features, every operation has an `operationId`.
- Name a group change waiting on a vote or notice a "proposal", never a "decision".
- Every error response uses `#/components/schemas/Error`.
