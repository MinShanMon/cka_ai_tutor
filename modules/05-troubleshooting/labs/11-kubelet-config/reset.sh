#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/t11-node" 2>/dev/null || first_worker)
nexec "$W" - <<SH
set -e
B=$BACKUP_DIR/t11
cp \$B/config.yaml /var/lib/kubelet/config.yaml
[ -f \$B/dropin.path ] && cp \$B/dropin.conf "\$(cat \$B/dropin.path)"
systemctl daemon-reload; systemctl restart kubelet
SH
wait_for 120 node_ready "$W" && info "$W Ready" || warn "$W not Ready yet"
