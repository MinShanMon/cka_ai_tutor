#!/usr/bin/env bash
# Namespace c01, a pending CSR for user jane (key + CSR in ~/cka-labs/c01/).
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
need openssl
reset_ns c01
kubectl delete csr jane --ignore-not-found >/dev/null
for r in role/pod-reader role/deploy-manager rolebinding/pod-reader-jane rolebinding/devs-deploy; do kubectl -n c01 delete "$r" --ignore-not-found >/dev/null; done
rm -f "${CKA_ANS:?}"/c01-*; D="$CKA_WORK/c01"; rm -rf "${D:?}"; mkdir -p "$D"
openssl genrsa -out "$D/jane.key" 2048 2>/dev/null
openssl req -new -key "$D/jane.key" -subj "/CN=jane/O=devs" -out "$D/jane.csr" 2>/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: jane}
spec:
  request: $(base64 < "$D/jane.csr" | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: [client auth]
YAML
kubectl -n c01 create deploy web --image="$IMG_NGINX" >/dev/null
info "namespace c01 ready; jane's key and CSR are in $D"
