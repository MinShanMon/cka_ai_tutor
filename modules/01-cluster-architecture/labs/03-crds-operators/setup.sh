#!/usr/bin/env bash
# Clean slate for cert-manager + a custom CRD (backups.ops.cka.io). Adds the jetstack helm repo.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/cert-manager.sh" >/dev/null
if helm -n cert-manager status cert-manager >/dev/null 2>&1; then
  info "removing previous cert-manager install"
  helm -n cert-manager uninstall cert-manager --wait >/dev/null 2>&1 || true
fi
kubectl delete clusterissuer selfsigned --ignore-not-found >/dev/null 2>&1 || true
for c in $(kubectl get crd -o name | grep -E 'cert-manager\.io|acme\.cert-manager\.io' || true); do kubectl delete "$c" --wait=false >/dev/null; done
kubectl delete ns cert-manager --ignore-not-found --wait=false >/dev/null
reset_ns c03
rm -f "${CKA_ANS:?}"/c03-*
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: backups.ops.cka.io}
spec:
  group: ops.cka.io
  scope: Namespaced
  names: {plural: backups, singular: backup, kind: Backup, shortNames: [bk]}
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [schedule, retention]
            properties:
              schedule: {type: string}
              retention: {type: integer, minimum: 1}
              target: {type: string}
YAML
kubectl wait --for=condition=Established crd/backups.ops.cka.io --timeout=30s >/dev/null
info "ready: helm repo 'jetstack' added, CRD backups.ops.cka.io installed, namespace c03"
