#!/usr/bin/env bash
# Return every VM to snapshot "$SNAPSHOT" (the clean cluster). ~2-4 min.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
for n in $NODES; do multipass info "$n.$SNAPSHOT" >/dev/null 2>&1 || die "no snapshot $n.$SNAPSHOT (run ./snapshot.sh on a healthy cluster)"; done
t0=$(date +%s)
info "stopping VMs"; vm_stop --force $NODES 2>/dev/null || vm_stop $NODES
for n in $NODES; do multipass restore --destructive "$n.$SNAPSHOT" >/dev/null; info "$n restored"; done
info "starting VMs"; vm_start $NODES
# IPs can change after a restart on macOS: refresh /etc/hosts + kubeconfig if needed
hosts=""; for n in $NODES; do hosts="$hosts$(vm_ip "$n") $n\n"; done
for n in $NODES; do vm_sh "$n" "sed -i '/ cka-/d' /etc/hosts; printf '$hosts' >> /etc/hosts"; done
"$LL/kubeconfig.sh" >/dev/null
wait_api 150 || die "API server not back; ./doctor.sh"
wait_nodes_ready 150 || warn "not all nodes Ready yet"
info "restored in $(( $(date +%s) - t0 ))s"
