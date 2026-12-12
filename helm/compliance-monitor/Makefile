CHART := helm/compliance-monitor
RELEASE := cm-test
K8S_VERSION := 1.31.0

.PHONY: lint template test docs diff clean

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

clean:
	rm -rf $(CHART)/charts $(CHART)/*.tgz