{{/*
  Creates an allowlist formatted for nginx.

  Usage:
    {{ include "ltic-common.networks.sources" (list $ .Values.ingress.allowFrom) }}

  Each entry is a CIDR, or the name of a network in .Values.networks. ArgoCD loads those from
    "devops/configuration/networks/networks.yaml".
*/}}
{{- define "ltic-common.networks.sources" -}}
  {{- $networks := (index . 0).Values.networks | default dict -}}
  {{- $cidrs := list -}}
  {{- range (index . 1) -}}
    {{- $entry := toString . -}}
    {{- if regexMatch "^[a-z][A-Za-z0-9]*$" $entry -}}
      {{- $named := required (printf "network %s is not in .Values.networks (devops/configuration networks/networks.yaml)" $entry) (index $networks $entry) -}}
      {{- $cidrs = concat $cidrs $named -}}
    {{- else -}}
      {{- $cidrs = append $cidrs $entry -}}
    {{- end -}}
  {{- end -}}
  {{- $cidrs | uniq | join "," -}}
{{- end -}}
