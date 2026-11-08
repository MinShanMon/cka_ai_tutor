#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
D="$CKA_WORK/c05/overlays/prod"
printf 'apiVersion: v1\nkind: Namespace\nmetadata: {name: c05-prod}\n' > "$D/namespace.yaml"
cat > "$D/kustomization.yaml" <<'Y'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources: [../../base, namespace.yaml]
namespace: c05-prod
namePrefix: prod-
labels:
- pairs: {env: prod}
  includeSelectors: true
replicas:
- {name: web, count: 3}
images:
- {name: nginx, newTag: 1.31-alpine}
configMapGenerator:
- {name: app-config, behavior: merge, literals: [MODE=prod]}
Y
kubectl apply -k "$D" >/dev/null
wait_deploy c05-prod prod-web 120
