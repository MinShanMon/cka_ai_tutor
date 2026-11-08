#!/usr/bin/env bash
# Install Gateway API standard-channel CRDs unless already present.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
if kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  info "Gateway API CRDs present ($(kj crd gateways.gateway.networking.k8s.io '{.metadata.annotations.gateway\.networking\.k8s\.io/bundle-version}'))"
  exit 0
fi
info "installing Gateway API $GATEWAY_API_VERSION (standard channel)"
kubectl apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/${GATEWAY_API_VERSION}/standard-install.yaml" >/dev/null
kubectl wait --for=condition=Established crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=60s >/dev/null
info "Gateway API CRDs installed"
