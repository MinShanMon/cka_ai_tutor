#!/usr/bin/env bash
# Destroy the local lab (VMs, snapshots, kubeconfig). Asks first unless -y.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
if [ "${1:-}" != "-y" ]; then
  printf 'Delete VMs %s, their snapshots and %s? [y/N] ' "$NODES" "$KCFG"; read -r a; [ "$a" = y ] || [ "$a" = Y ] || exit 0
fi
for n in $NODES; do multipass delete "$n" >/dev/null 2>&1 && info "deleted $n" || true; done
multipass purge
rm -f "${KCFG:?}"
info "local lab removed (ssh key kept in local-lab/.state/)"
