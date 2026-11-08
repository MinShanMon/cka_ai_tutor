#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check "overlay builds (kubectl kustomize)" kubectl kustomize "$CKA_WORK/c05/overlays/prod"
check "base untouched (still 1 replica, MODE=dev)" sh -c "grep -q 'replicas: 1' '$CKA_WORK/c05/base/deployment.yaml' && grep -q 'MODE=dev' '$CKA_WORK/c05/base/kustomization.yaml'"
check_retry "deployment c05-prod/prod-web 3/3 ready" 60 deploy_ready c05-prod prod-web 3
check_eq "image nginx:1.31-alpine" "$(kj -n c05-prod deploy prod-web '{.spec.template.spec.containers[0].image}')" "nginx:1.31-alpine"
check_eq "label env=prod on deployment, selector and pods" "$(kj -n c05-prod deploy prod-web '{.metadata.labels.env}/{.spec.selector.matchLabels.env}/{.spec.template.metadata.labels.env}')" "prod/prod/prod"
check_eq "service prod-web selects env=prod" "$(kj -n c05-prod svc prod-web '{.spec.selector.env}')" "prod"
cm=$(kj -n c05-prod deploy prod-web '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')
check "deployment uses generated configmap prod-app-config-<hash>" sh -c "echo '$cm' | grep -Eq '^prod-app-config-[a-z0-9]+$'"
check_eq "configmap MODE=prod" "$(kj -n c05-prod cm "$cm" '{.data.MODE}')" "prod"
check_retry "pods see MODE=prod" 30 sh -c "kubectl -n c05-prod exec deploy/prod-web -- printenv MODE | grep -qx prod"
verify_done
