# Sangh API spec

The OpenAPI contract for the Sangh API (`/v1`). It is the single source of truth shared by:

- [`monolith-backend`](https://github.com/sangh-social/monolith-backend): generates Go server interfaces and types with oapi-codegen
- [`mobile-app`](https://github.com/sangh-social/mobile-app): generates the Dart client with openapi-generator
- the later microservices backend, which implements the same contract

## Working on the spec

```sh
make lint      # Redocly lint (needs Node.js)
make preview   # docs preview on http://localhost:8081
```

## Releasing

1. Change `openapi.yaml`, bump `info.version`, and run `make lint`.
2. Commit, then tag the release with the same version: `git tag v0.2.0 && git push --tags`.
3. In each consumer repo, pin the new tag and regenerate (`make spec-update SPEC_VERSION=v0.2.0 && make gen` in `monolith-backend`).

Additive changes (new endpoints, new optional fields) are minor versions. Breaking changes go to a new `/v2` path.

## Mock server

While an endpoint is not built yet, the app can run against a mock:

```sh
make mock      # Prism mock server on http://localhost:4010
```
