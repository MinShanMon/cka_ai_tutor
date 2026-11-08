#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/c09-node")
E="--endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
nexec "$CP" "ETCDCTL_API=3 etcdctl $E snapshot save /root/cka-backup/etcd.db" >/dev/null
kubectl -n c09 create cm after-backup --from-literal=x=y >/dev/null
nexec "$CP" "etcdutl snapshot restore /root/cka-backup/etcd.db --data-dir /var/lib/etcd-restore >/dev/null 2>&1 && sed -i 's#path: /var/lib/etcd\$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml"
sleep 30; wait_for 300 api_up
wait_for 60 sh -c '! kubectl -n c09 get cm after-backup'
