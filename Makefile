REDOCLY := npx --yes @redocly/cli@1
PRISM   := npx --yes @stoplight/prism-cli@5

.PHONY: lint preview mock

lint:
	$(REDOCLY) lint openapi.yaml

preview:
	$(REDOCLY) preview-docs openapi.yaml --port 8081

mock:
	$(PRISM) mock openapi.yaml --port 4010
