#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n c02 create sa monitor >/dev/null
kubectl create clusterrole node-viewer --verb=get,list,watch --resource=nodes >/dev/null
kubectl create clusterrolebinding monitor-node-viewer --clusterrole=node-viewer --serviceaccount=c02:monitor >/dev/null
kubectl -n c02 set serviceaccount deploy monitor monitor >/dev/null
kubectl -n c02 create sa auditor >/dev/null
kubectl -n c02 patch sa auditor -p '{"automountServiceAccountToken":false}' >/dev/null
kubectl -n c02-apps create rolebinding auditor-view --clusterrole=view --serviceaccount=c02:auditor >/dev/null
kubectl auth can-i list pods -n default --as=system:serviceaccount:c02:auditor > "$CKA_ANS/c02-auditor-default.txt" || true
wait_deploy c02 monitor
