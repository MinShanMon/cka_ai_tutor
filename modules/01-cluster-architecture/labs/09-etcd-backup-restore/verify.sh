#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/c09-node" 2>/dev/null || control_plane_node)
check "snapshot /root/cka-backup/etcd.db is valid" nexec "$CP" 'etcdutl snapshot status /root/cka-backup/etcd.db'
check "restored data dir /var/lib/etcd-restore/member exists" nexec "$CP" 'test -d /var/lib/etcd-restore/member'
check "etcd manifest uses hostPath /var/lib/etcd-restore" nexec "$CP" 'grep -q "path: /var/lib/etcd-restore" /etc/kubernetes/manifests/etcd.yaml'
check_retry "API server healthy" 120 api_up
check "etcd endpoint health" nexec "$CP" 'ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key endpoint health'
check "configmap c09/keep-me exists" kubectl -n c09 get cm keep-me
check "configmap c09/after-backup is gone (cluster rolled back)" sh -c '! kubectl -n c09 get cm after-backup'
check_retry "all nodes Ready" 60 sh -c "! kubectl get nodes --no-headers | grep -v ' Ready'"
verify_done
