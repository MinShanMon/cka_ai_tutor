#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n c01 create role pod-reader --verb=get,list,watch --resource=pods,pods/log >/dev/null
kubectl -n c01 create rolebinding pod-reader-jane --role=pod-reader --user=jane >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: deploy-manager, namespace: c01}
rules:
- {apiGroups: [apps], resources: [deployments], verbs: [get, list, create, update, patch, delete]}
- {apiGroups: [apps], resources: [deployments/scale], verbs: [update, patch]}
YAML
kubectl -n c01 create rolebinding devs-deploy --role=deploy-manager --group=devs >/dev/null
kubectl certificate approve jane >/dev/null
wait_for 30 sh -c "kubectl get csr jane -o jsonpath='{.status.certificate}' | grep -q ."
kubectl get csr jane -o jsonpath='{.status.certificate}' | base64 --decode > "$CKA_ANS/c01-jane.crt"
kubectl auth can-i delete pods -n c01 --as jane > "$CKA_ANS/c01-canidelete.txt" || true
