#!/usr/bin/env bash
# Add the jetstack helm repo (the lab itself installs cert-manager). --install installs it too.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
"$CKA_ROOT/scripts/components/helm.sh" >/dev/null
helm repo add jetstack https://charts.jetstack.io --force-update >/dev/null
helm repo update jetstack >/dev/null
if [ "${1:-}" = "--install" ]; then
  helm upgrade --install cert-manager jetstack/cert-manager --version "$CERT_MANAGER_VERSION" \
    -n cert-manager --create-namespace --set crds.enabled=true --wait --timeout 4m >/dev/null
  info "cert-manager $CERT_MANAGER_VERSION installed"
fi
