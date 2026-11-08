#!/usr/bin/env bash
# Install Traefik as Ingress controller (IngressClass "traefik") AND Gateway API controller
# (GatewayClass "traefik"). Service: NodePort 30080 (http) / 30443 (https).
# Note: Traefik maps Gateway listeners to its entryPoints, so Gateway listener port = 8000 (web).
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
"$CKA_ROOT/scripts/components/gateway-api.sh"
"$CKA_ROOT/scripts/components/helm.sh" >/dev/null
if helm -n traefik status traefik >/dev/null 2>&1 && pods_ready traefik app.kubernetes.io/name=traefik; then
  info "traefik already installed"; exit 0
fi
info "installing traefik chart $TRAEFIK_CHART_VERSION"
helm upgrade --install traefik oci://ghcr.io/traefik/helm/traefik --version "$TRAEFIK_CHART_VERSION" \
  -n traefik --create-namespace \
  --set providers.kubernetesGateway.enabled=true \
  --set providers.kubernetesIngress.enabled=true \
  --set gateway.enabled=false \
  --set gatewayClass.enabled=true --set gatewayClass.name=traefik \
  --set ingressClass.enabled=true --set ingressClass.name=traefik --set ingressClass.isDefaultClass=false \
  --set service.type=NodePort \
  --set ports.web.nodePort=30080 --set ports.websecure.nodePort=30443 \
  --wait --timeout 3m >/dev/null
wait_for 60 sh -c '[ "$(kubectl get gatewayclass traefik -o jsonpath="{.status.conditions[?(@.type==\"Accepted\")].status}")" = True ]' \
  || warn "GatewayClass traefik not Accepted yet"
info "traefik ready (IngressClass traefik, GatewayClass traefik, svc traefik.traefik:80)"
