#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/traefik.sh"
reset_ns n08
for v in v1 v2; do
  kubectl -n n08 create deploy app-$v --image="$IMG_WHOAMI" >/dev/null; kubectl -n n08 expose deploy app-$v --port=80 >/dev/null
done
kubectl -n n08 apply -f - >/dev/null <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: gw}
spec:
  gatewayClassName: traefik
  listeners: [{name: http, protocol: HTTP, port: 8000, allowedRoutes: {namespaces: {from: Same}}}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: legacy}
spec:
  ingressClassName: traefik
  rules:
  - host: legacy.cka.test
    http:
      paths:
      - {path: /api, pathType: Prefix, backend: {service: {name: app-v1, port: {number: 80}}}}
      - {path: /, pathType: Prefix, backend: {service: {name: app-v2, port: {number: 80}}}}
YAML
ensure_client n08
wait_deploy n08 app-v1; wait_deploy n08 app-v2
info "namespace n08 ready: Gateway gw, services app-v1/app-v2, Ingress legacy"
