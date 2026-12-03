{{/*
Expand the name of the chart.
*/}}
{{- define "kubernetes-event-exporter.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "kubernetes-event-exporter.fullname" -}}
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
{{- define "kubernetes-event-exporter.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "kubernetes-event-exporter.labels" -}}
helm.sh/chart: {{ include "kubernetes-event-exporter.chart" . }}
{{ include "kubernetes-event-exporter.selectorLabels" . }}
app.kubernetes.io/namespace: {{ .Release.Namespace }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/component: kubernetes-event-exporter
{{- if .Values.commonLabels }}
{{- toYaml .Values.commonLabels | nindent 0 }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "kubernetes-event-exporter.selectorLabels" -}}
app.kubernetes.io/name: {{ include "kubernetes-event-exporter.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "kubernetes-event-exporter.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "kubernetes-event-exporter.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Create default config for leader election when replicaCount is greater than 1
*/}}
{{- define "kubernetes-event-exporter.leaderElectionConfig" -}}
  {{- if gt (int64 .Values.replicaCount) 1 -}}
leaderElection:
  enabled: true
  leaderElectionID: {{ include "kubernetes-event-exporter.fullname" . }}-leader-election
  {{- else -}}
leaderElection: {}
  {{- end -}}
{{- end -}}

{{/*
Create final config by merging user supplied config and default config
*/}}
{{- define "kubernetes-event-exporter.config" -}}
  {{- $leaderElectionConfig := fromYaml (include "kubernetes-event-exporter.leaderElectionConfig" .) -}}
  {{- $config := .Values.config }}
  {{- if kindIs "string" $config }}
    {{- $config = fromYaml (tpl $config .) }}
  {{- end }}
  {{- toYaml (mergeOverwrite $leaderElectionConfig $config) }}
{{- end -}}

{{/*
Returns a non-empty string if at least one HTTPRoute is enabled
*/}}
{{- define "kubernetes-event-exporter.httpRouteEnabled" -}}
{{- range $name, $route := .Values.httpRoutes }}{{- if $route.enabled }}true{{- end }}{{- end }}
{{- end -}}
