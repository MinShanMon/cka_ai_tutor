#!/usr/bin/env bash
# Save the current (healthy) cluster as snapshot "$SNAPSHOT" on every VM.
# Multipass needs stopped VMs for snapshots: stop -> snapshot -> start (~1-2 min).
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
[ "${1:-}" = "--force" ] || { wait_api 15 && wait_nodes_ready 15; } || die "cluster not healthy; fix it first (./doctor.sh) or use --force"
info "stopping VMs"; vm_stop $NODES
for n in $NODES; do
  multipass delete --purge "$n.$SNAPSHOT" >/dev/null 2>&1 || true
  multipass snapshot --name "$SNAPSHOT" --comment "cka-tutor clean $(date +%F)" "$n" >/dev/null
  info "snapshot $n.$SNAPSHOT saved"
done
info "starting VMs"; vm_start $NODES
sync_hosts; "$LL/kubeconfig.sh" >/dev/null   # IPs can change on restart
wait_api 120 && wait_nodes_ready 150 && info "cluster back up" || warn "cluster still starting: ./doctor.sh in a minute"
