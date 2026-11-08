#!/usr/bin/env bash
# A kustomize base + empty prod overlay in ~/cka-labs/c05/.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl delete ns c05-prod --ignore-not-found --wait=true --timeout=90s >/dev/null 2>&1 || true
D="$CKA_WORK/c05"; rm -rf "${D:?}"; mkdir -p "$D/base" "$D/overlays/prod"
cat > "$D/base/deployment.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers:
      - name: nginx
        image: $IMG_NGINX
        envFrom: [{configMapRef: {name: app-config}}]
YAML
cat > "$D/base/service.yaml" <<'YAML'
apiVersion: v1
kind: Service
metadata: {name: web}
spec:
  selector: {app: web}
  ports: [{port: 80}]
YAML
cat > "$D/base/kustomization.yaml" <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources: [deployment.yaml, service.yaml]
configMapGenerator:
- name: app-config
  literals: [MODE=dev]
YAML
cat > "$D/overlays/prod/kustomization.yaml" <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
# TODO: complete this overlay (see task)
YAML
info "kustomize files ready in $D"
