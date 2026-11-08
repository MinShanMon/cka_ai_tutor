#!/usr/bin/env bash
# DESTRUCTIVE: breaks kube-scheduler (kubeconfig path) and kube-controller-manager (command typo).
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); [ -n "$CP" ] || die "no control plane node found"
echo "$CP" > "$CKA_SESSION/t13-node"
reset_ns t13
fresh=1
for c in kube-scheduler kube-controller-manager; do
  [ "$(kj -n kube-system pod "$c-$CP" '{.status.conditions[?(@.type=="Ready")].status}')" = True ] || fresh=0
done
nexec "$CP" - <<SH
set -e
B=$BACKUP_DIR/t13; D=/etc/kubernetes/manifests; mkdir -p \$B
if [ "$fresh" = 1 ] || [ ! -f \$B/kube-scheduler.yaml ]; then cp \$D/kube-scheduler.yaml \$D/kube-controller-manager.yaml \$B/; fi
sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler.config#' \$D/kube-scheduler.yaml
sed -i 's#^\(\s*- \)kube-controller-manager\s*\$#\1kube-controller-manger#' \$D/kube-controller-manager.yaml
SH
sleep 20
kubectl -n t13 create deploy web --image="$IMG_NGINX" --replicas=2 >/dev/null
info "scheduler + controller-manager broken on $CP; deployment t13/web created. Stuck? reset-lab.sh 05 13"
