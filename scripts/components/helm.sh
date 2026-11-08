#!/usr/bin/env bash
# Ensure helm is on PATH. Uses an existing helm if present, else downloads the pinned
# version for this OS/arch into ~/.local/bin (no sudo).
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
if command -v helm >/dev/null 2>&1; then
  info "helm present: $(helm version --short 2>/dev/null)"; exit 0
fi
os=$(cka_os); arch=$(cka_arch)
info "downloading helm $HELM_VERSION ($os/$arch)"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-${os}-${arch}.tar.gz" | tar -xz -C "$tmp"
mkdir -p "$HOME/.local/bin"; mv "$tmp/${os}-${arch}/helm" "$HOME/.local/bin/helm"; chmod +x "$HOME/.local/bin/helm"
info "helm installed: $("$HOME/.local/bin/helm" version --short)"
