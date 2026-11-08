#!/usr/bin/env bash
# DESTRUCTIVE: two kubelet misconfigurations on the first worker (config file + systemd drop-in).
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || die "this lab needs at least one worker node"
echo "$W" > "$CKA_SESSION/t11-node"
fresh=0; node_ready "$W" && fresh=1
nexec "$W" - <<SH
set -e
B=$BACKUP_DIR/t11; mkdir -p \$B
DROPIN=\$(grep -l KUBELET_KUBECONFIG_ARGS \$(systemctl show kubelet -p DropInPaths --value) 2>/dev/null | head -1 || true)
if [ "$fresh" = 1 ] || [ ! -f \$B/config.yaml ]; then
  cp /var/lib/kubelet/config.yaml \$B/config.yaml
  [ -n "\$DROPIN" ] && cp "\$DROPIN" \$B/dropin.conf && echo "\$DROPIN" > \$B/dropin.path
fi
sed -i 's#^\(\s*clientCAFile:\).*#\1 /etc/kubernetes/pki/ca-cert.pem#' /var/lib/kubelet/config.yaml
[ -n "\$DROPIN" ] && sed -i 's#--kubeconfig=/etc/kubernetes/kubelet.conf#--kubeconfig=/etc/kubernetes/kubelet-conf.yaml#' "\$DROPIN"
systemctl daemon-reload
systemctl restart kubelet || true
SH
info "waiting for $W to become NotReady (up to 90s)"
wait_for 90 sh -c "[ \"\$(kubectl get node $W -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" != True ]" || warn "node still Ready; it will flip shortly"
info "kubelet on $W is misconfigured. If you get stuck: reset-lab.sh 05 11"
