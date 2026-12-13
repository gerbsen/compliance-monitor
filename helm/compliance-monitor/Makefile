CHART := helm/compliance-monitor
RELEASE := cm-test
K8S_VERSION := 1.31.0

# Run from the repo root, e.g.: make -f helm/compliance-monitor/Makefile lint
.DEFAULT_GOAL := help
.PHONY: help lint template test docs diff clean

## Show this help
help:
	@awk 'BEGIN { printf "\nUsage: make -f helm/compliance-monitor/Makefile \033[36m<target>\033[0m\n\n" } /^## / { desc = substr($$0, 4); next } /^[a-zA-Z0-9_-]+:/ { t = $$0; sub(/:.*/, "", t); printf "  \033[36m%-8s\033[0m %s\n", t, (desc ? desc : $$0); desc = ""; next } { desc = "" }' $(MAKEFILE_LIST)

## Render the chart to stdout
template:
	helm template $(RELEASE) $(CHART)

## Lint strictly and validate rendered output against kubernetes schemas
lint:
	helm lint --strict $(CHART)
	helm template $(RELEASE) $(CHART) | kubeconform -strict -summary -kubernetes-version $(K8S_VERSION)

## Run helm unit tests (requires the helm-unittest plugin)
test:
	helm unittest $(CHART) -f tests/web_test.yaml

## Regenerate README.md from values.yaml comments (helm-docs style)
docs:
	helm-docs -t .helmdocstpl -o README.md $(CHART) 2>/dev/null || helm-docs $(CHART)

## Render and diff against a saved baseline (BASELINE=/tmp/before.yaml make diff)
diff:
	helm template $(RELEASE) $(CHART) > /tmp/after.yaml
	@diff -u $(or $(BASELINE),/tmp/before.yaml) /tmp/after.yaml || true

## Remove build artifacts (packaged charts, charts/ subchart copies)
clean:
	rm -rf $(CHART)/charts $(CHART)/*.tgz