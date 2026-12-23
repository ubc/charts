# ltic-common (library chart)

Template helpers shared by LTIC charts. Add it once as a dependency and call its helpers with
`include "ltic-common.<area>.<name>"`.

```yaml
# Chart.yaml
dependencies:
  - name: ltic-common
    version: "~0.1.0"
    repository: https://ubc.github.io/charts
```

One version covers every helper, so a breaking change to any of them is a new minor version
(0.1.x -> 0.2.0) and charts move to it when they are ready.

## networks: `ltic-common.networks.sources`

Turns an ingress allowlist into the CIDRs nginx needs. The network names and their ranges live in
one file, devops/configuration `networks/networks.yaml`, which ArgoCD loads as Helm values ahead
of each app's own values file.

```yaml
# templates/ingress.yaml (annotations)
{{- with .Values.ingress.allowFrom }}
nginx.ingress.kubernetes.io/whitelist-source-range: {{ include "ltic-common.networks.sources" (list $ .) | quote }}
{{- end }}

# values.yaml
ingress:
  allowFrom: []   # CIDRs or network names, e.g. [lticOffice, lticVpn, 10.93.0.96/27]
```

An entry that looks like a name (`lticVpn`) is looked up in `.Values.networks`; a missing name
fails the render. Anything else is passed through as a CIDR. Duplicates are dropped.
