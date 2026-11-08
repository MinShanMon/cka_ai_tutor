#!/usr/bin/env bash
# Optional standalone kustomize (kubectl apply -k / kubectl kustomize work without it).
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
command -v kustomize >/dev/null 2>&1 && { info "kustomize present"; exit 0; }
os=$(cka_os); arch=$(cka_arch); v="${KUSTOMIZE_VERSION}"
mkdir -p "$HOME/.local/bin"
curl -fsSL "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2F${v}/kustomize_${v}_${os}_${arch}.tar.gz" | tar -xz -C "$HOME/.local/bin" kustomize
info "kustomize $v installed in ~/.local/bin"
