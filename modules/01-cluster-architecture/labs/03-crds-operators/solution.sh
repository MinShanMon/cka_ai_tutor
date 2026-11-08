#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
helm install cert-manager jetstack/cert-manager --version "$CERT_MANAGER_VERSION" -n cert-manager --create-namespace --set crds.enabled=true --wait --timeout 5m >/dev/null
kubectl get crd -o jsonpath='{range .items[?(@.spec.group=="cert-manager.io")]}{.metadata.name}{"\n"}{end}' > "$CKA_ANS/c03-crds.txt"
wait_for 60 sh -c 'kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata: {name: selfsigned}
spec: {selfSigned: {}}
YAML'
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: cert-manager.io/v1
kind: Certificate
metadata: {name: web-cert, namespace: c03}
spec:
  secretName: web-tls
  dnsNames: [web.c03.svc]
  issuerRef: {name: selfsigned, kind: ClusterIssuer}
---
apiVersion: ops.cka.io/v1alpha1
kind: Backup
metadata: {name: nightly, namespace: c03}
spec: {schedule: "0 2 * * *", retention: 7, target: etcd}
YAML
wait_for 60 kubectl -n c03 get secret web-tls
