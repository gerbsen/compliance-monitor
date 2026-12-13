{{/*
Expand the name of the chart.
*/}}
{{- define "compliance-monitor.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this
(by the DNS naming spec). If release name contains chart name it will be used
as a full name.
*/}}
{{- define "compliance-monitor.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "compliance-monitor.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels.
*/}}
{{- define "compliance-monitor.labels" -}}
helm.sh/chart: {{ include "compliance-monitor.chart" . }}
{{ include "compliance-monitor.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.Version | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels. Keep minimal and stable (immutable on Deployments).
*/}}
{{- define "compliance-monitor.selectorLabels" -}}
app.kubernetes.io/name: {{ include "compliance-monitor.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Component-specific selector labels (web / postgres).
*/}}
{{- define "compliance-monitor.webSelectorLabels" -}}
{{ include "compliance-monitor.selectorLabels" . }}
app.kubernetes.io/component: web
{{- end }}

{{- define "compliance-monitor.postgresSelectorLabels" -}}
{{ include "compliance-monitor.selectorLabels" . }}
app.kubernetes.io/component: postgres
{{- end }}

{{/*
Resource names per component, derived from the fullname.
*/}}
{{- define "compliance-monitor.webName" -}}
{{- printf "%s-web" (include "compliance-monitor.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "compliance-monitor.postgresName" -}}
{{- printf "%s-postgres" (include "compliance-monitor.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Name of the secret holding the database password.
*/}}
{{- define "compliance-monitor.dbSecretName" -}}
{{- default (printf "%s-db-password" (include "compliance-monitor.fullname" .)) .Values.postgres.existingSecret }}
{{- end }}

{{/*
Name of the ConfigMap holding bootstrap.yaml.
*/}}
{{- define "compliance-monitor.bootstrapConfigName" -}}
{{- printf "%s-bootstrap" (include "compliance-monitor.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Name of the PVC for postgres data.
*/}}
{{- define "compliance-monitor.postgresPvcName" -}}
{{- printf "%s-postgres-data" (include "compliance-monitor.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
web image reference, defaulting tag to Chart.Version (the single source of
truth shared with the chart package version).
*/}}
{{- define "compliance-monitor.webImage" -}}
{{- printf "%s:%s" (.Values.web.image.repository | default .Chart.Name) (.Values.web.image.tag | default .Chart.Version) }}
{{- end }}

{{/*
postgres image reference.
*/}}
{{- define "compliance-monitor.postgresImage" -}}
{{- printf "%s:%s" .Values.postgres.image.repository (.Values.postgres.image.tag | default "16") }}
{{- end }}