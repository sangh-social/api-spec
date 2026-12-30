# Sangh API spec

The OpenAPI contract for the Sangh API. It is the single source of truth shared by:

- [`monolith-backend`](https://github.com/sangh-social/monolith-backend): generates Go server interfaces and types with oapi-codegen
- [`mobile-app`](https://github.com/sangh-social/mobile-app): generates the Dart client with openapi-generator
- the later microservices backend, which implements the same contract

## Working on the spec

You need Docker, Node.js, and Go for the git hooks.

```sh
make setup     # install the git hooks (once)
make check     # everything CI runs
make preview   # build the docs page, .cache/docs.html
make mock      # mock API on http://localhost:4010, for endpoints that are not built yet
```

| Check | Catches |
| --- | --- |
| `make lint` | Invalid OpenAPI, `allOf`/`oneOf`/`anyOf`, unnamed schemas, responses without an example |
| `make breaking` | Changes that would break apps built on the last release |
| `make dart-check` | A spec whose generated Dart client does not compile |
| `make secrets` | Secrets in the git history |

## Compatibility

There is one API, with no version in the path. It must keep working for every app version at or above the minimum, so a removal takes several releases: add the new field or endpoint, ship the app that uses it, raise the minimum app version, then remove the old one.

- **Fine:** new endpoints, new optional request fields, new response fields, new enum values.
- **Breaking:** removing or renaming a field, making a request field required, or making its rules stricter.

`make breaking` compares the spec with the latest release tag. For a planned breaking change, add the line it prints to `oasdiff-exceptions.txt` with the reason, so it is reviewed in the pull request. It does not notice changes to `servers`.

Additions are minor versions. From 1.0.0, a removal is a major version; before that, it is a minor one.

## Releasing

1. Branch from `staging`, change `openapi.yaml`, bump `info.version` if this release has not bumped it yet, and open a pull request into `staging` (squash merge).
2. To release, open a pull request from `staging` into `main` (merge commit).
3. Tag the merge commit on `main` with the same version: `git tag v0.2.0 && git push origin v0.2.0`. CI fails if the tag and `info.version` differ.
4. In each consumer repo, pin the new tag and regenerate (`make spec V=v0.2.0` in `monolith-backend`).
5. Empty `oasdiff-exceptions.txt` in the next pull request.
