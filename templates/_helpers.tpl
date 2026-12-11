{{/*
Expand the name of the chart.
*/}}
{{- define "plone.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "plone.fullname" -}}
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
{{- define "plone.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "plone.labels" -}}
helm.sh/chart: {{ include "plone.chart" . }}
{{ include "plone.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "plone.selectorLabels" -}}
app.kubernetes.io/name: {{ include "plone.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "plone.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "plone.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Whether an externalSecret.extra entry is enabled: "true" or "".
Its enabled value goes through tpl and must render "true" or "false".
Usage: include "plone.externalSecret.isEnabled" (dict "entry" . "root" $)
*/}}
{{- define "plone.externalSecret.isEnabled" -}}
{{- $enabled := tpl (toString .entry.enabled) .root | trim }}
{{- if eq $enabled "true" }}true
{{- else if ne $enabled "false" }}
{{- fail (printf "externalSecret.extra %q: enabled must render \"true\" or \"false\", got %q" .entry.name $enabled) }}
{{- end }}
{{- end }}

{{/*
ExternalSecret data items, with remoteRef.key rendered through tpl.
Usage: include "plone.externalSecret.data" (dict "data" .Values.externalSecret.secrets "root" $)
*/}}
{{- define "plone.externalSecret.data" -}}
{{- range .data }}
- secretKey: {{ .secretKey }}
  remoteRef:
    key: {{ tpl .remoteRef.key $.root }}
    property: {{ .remoteRef.property }}
{{- end }}
{{- end }}

{{/*
envFrom items for the enabled externalSecret.extra entries; empty when none is.
*/}}
{{- define "plone.externalSecret.extraEnvFrom" -}}
{{- range .Values.externalSecret.extra }}
{{- if include "plone.externalSecret.isEnabled" (dict "entry" . "root" $) }}
- secretRef:
    name: {{ include "plone.fullname" $ }}-{{ .name }}
{{- end }}
{{- end }}
{{- end }}
