# compliance-monitor

![Version: 0.0.1](https://img.shields.io/badge/Version-0.0.1-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.0.1](https://img.shields.io/badge/AppVersion-0.0.1-informational?style=flat-square)

Helm chart for the SCS compliance monitor (FastAPI + PostgreSQL), converted
from `compliance-monitor/docker-compose.yml` with kompose and then refactored
to idiomatic Helm. Routing and TLS are handled by the cluster's ingress
controller (optionally with cert-manager); no reverse proxy is part of this
chart.

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| SovereignCloudStack |  |  |

## Requirements

Kubernetes: `>=1.31.0-0`

## Install

There is no published image for the `web` service yet (the compose file builds
it locally), so build and push one first and point the chart at it:

```shell
docker build -t <registry>/compliance-monitor:<tag> compliance-monitor/
docker push <registry>/compliance-monitor:<tag>

helm install compliance-monitor helm/compliance-monitor \
  --set web.image.repository=<registry>/compliance-monitor \
  --set web.image.tag=<tag> \
  --set postgres.existingSecret=<secret-with-db-password-key>
```

For TLS, annotate the Ingress and add a `tls` entry according to your cluster's
ingress controller, e.g. with cert-manager:

```yaml
ingress:
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
  tls:
    - secretName: compliance-monitor-tls
      hosts:
        - compliance.sovereignit.cloud
```

## Design notes

- **Templates are baked into the image**: the Jinja templates live in the web
  image (the Dockerfile copies `templates/`), not in a ConfigMap, because their
  `{{ ... }}` syntax collides with Go templating and they are application code.
- **bootstrap.yaml is the chart's single source of truth**: it lives at
  `files/bootstrap.yaml`, is rendered into a ConfigMap, and the app/compose
  reference this path (via `SCM_BOOTSTRAP` / bind mount). It is deployment data
  (accounts and keys, re-loadable via SIGHUP), so it is not baked into the image.
- **Secret mounting**: the db-password secret is mounted as a single file at
  `/run/secrets/db-password`, not as a whole directory, because `/var/run` is a
  symlink to `/run` and Kubernetes must be able to create its serviceaccount
  mountpoint under `/run/secrets`.
- **Postgres security context**: capabilities are intentionally *not* dropped.
  The official postgres image's entrypoint runs as root and needs CHOWN/CHMOD/
  FOWNER to initialise the data directory; dropping them breaks init. Running
  postgres fully as non-root requires a pre-chowned PVC and is out of scope.

## Known gaps

- The `web` image has no published registry; set `web.image.*` before deploying
  on a cluster.
- Postgres does not run as `runAsNonRoot` (see design notes above); kube-linter
  will flag this.
- No PodDisruptionBudget, HPA, or NetworkPolicy is included; add them if your
  environment requires it.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` | Override the full resource name (defaults to "<release>-compliance-monitor") |
| imagePullSecrets | list | `[]` | Secrets used to pull images from private registries |
| ingress | object | `{"annotations":{},"className":"","enabled":true,"hosts":[{"host":"compliance.sovereignit.cloud","paths":[{"path":"/","pathType":"Prefix"}]}],"tls":[]}` | Ingress exposing the web service. Routing and TLS are handled by the cluster's ingress controller (optionally with cert-manager); no reverse proxy is part of this chart. |
| ingress.annotations | object | `{}` | Annotations, e.g. cert-manager.io/cluster-issuer: letsencrypt-prod |
| ingress.className | string | `""` | IngressClass name; empty uses the cluster default |
| ingress.enabled | bool | `true` | Create an Ingress resource |
| ingress.tls | list | `[]` | TLS configuration, e.g. `[{secretName: compliance-monitor-tls, hosts: [compliance.sovereignit.cloud]}]` |
| nameOverride | string | `""` | Override the chart name used in resource names and labels |
| postgres | object | `{"database":"compliance_monitor","existingSecret":"","image":{"pullPolicy":"IfNotPresent","repository":"postgres","tag":"16"},"password":"mysecretpassword","persistence":{"accessModes":["ReadWriteOnce"],"enabled":true,"existingClaim":"","size":"5Gi","storageClass":""},"port":5432,"resources":{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"256Mi"}},"serviceAccount":{"automountServiceAccountToken":false,"create":true,"name":""}}` | PostgreSQL database |
| postgres.database | string | `"compliance_monitor"` | Database name created on first init and used by the web app (SCM_DB_NAME) |
| postgres.existingSecret | string | `""` | Name of an existing secret containing the key "db-password". When set, no Secret is created by this chart. |
| postgres.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| postgres.image.repository | string | `"postgres"` | Image repository |
| postgres.image.tag | string | `"16"` | Image tag; pin to a minor version for reproducibility (e.g. "16.4") |
| postgres.password | string | `"mysecretpassword"` | Password for the postgres superuser. Only used when existingSecret is empty; a Secret is then created from it. For production set existingSecret to a secret containing key "db-password", or use an external-secrets / sealed-secrets controller. The default is a known dev password and MUST be changed outside development. |
| postgres.persistence.accessModes | list | `["ReadWriteOnce"]` | Access modes for the PVC |
| postgres.persistence.enabled | bool | `true` | Create and use a PersistentVolumeClaim for /var/lib/postgresql/data |
| postgres.persistence.existingClaim | string | `""` | Use an existing PVC instead of creating one |
| postgres.persistence.size | string | `"5Gi"` | Requested storage size |
| postgres.persistence.storageClass | string | `""` | StorageClass name; empty uses the cluster default. "-" disables it. |
| postgres.port | int | `5432` | Port PostgreSQL listens on (PGPORT) and the port the service exposes |
| postgres.resources | object | `{"limits":{"memory":"1Gi"},"requests":{"cpu":"100m","memory":"256Mi"}}` | Resource requests and limits for the postgres container |
| postgres.serviceAccount.automountServiceAccountToken | bool | `false` | Mount the projected service-account token (disabled; postgres does not need API access) |
| postgres.serviceAccount.create | bool | `true` | Create a dedicated ServiceAccount for the postgres pod |
| postgres.serviceAccount.name | string | `""` | Name of an existing ServiceAccount to use (overrides create) |
| web | object | `{"affinity":{},"baseUrl":"","extraEnv":[],"hcPassword":"","hcUser":"","image":{"pullPolicy":"IfNotPresent","repository":"","tag":""},"nodeSelector":{},"podAnnotations":{},"replicas":1,"resources":{"limits":{"memory":"512Mi"},"requests":{"cpu":"50m","memory":"128Mi"}},"serviceAccount":{"automountServiceAccountToken":false,"create":true,"name":""},"tolerations":[]}` | Web application (FastAPI compliance monitor) |
| web.affinity | object | `{}` | Affinity rules for web pods |
| web.baseUrl | string | `""` | Value of SCM_BASE_URL passed to the app. Empty omits the env var and the app falls back to '/' (relative links). |
| web.extraEnv | list | `[]` | Extra environment variables appended to the web container, e.g. `[{name: SCM_DB_USER, value: scm}]` |
| web.hcPassword | string | `""` | Password for the /healthz endpoint (SCM_HC_PASSWORD). Empty omits it. Do not commit; supply via --set or an external values file. |
| web.hcUser | string | `""` | Username for the /healthz endpoint (SCM_HC_USER). Empty omits it. |
| web.image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| web.image.repository | string | `""` | Image repository; defaults to the chart name. There is no published image yet, so build and push your own (see compliance-monitor/Dockerfile). |
| web.image.tag | string | `""` | Image tag; defaults to .Chart.AppVersion. Avoid "latest" for reproducible deployments. |
| web.nodeSelector | object | `{}` | Node selector for web pods |
| web.podAnnotations | object | `{}` | Annotations added to the web pod template |
| web.replicas | int | `1` | Number of web replicas |
| web.resources | object | `{"limits":{"memory":"512Mi"},"requests":{"cpu":"50m","memory":"128Mi"}}` | Resource requests and limits for the web container |
| web.serviceAccount.automountServiceAccountToken | bool | `false` | Mount the projected service-account token. The app does not talk to the Kubernetes API, so this is disabled by default. |
| web.serviceAccount.create | bool | `true` | Create a dedicated ServiceAccount for the web pod |
| web.serviceAccount.name | string | `""` | Name of an existing ServiceAccount to use (overrides create) |
| web.tolerations | list | `[]` | Tolerations for web pods |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)