#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
img() { kj -n t03 deploy "$1" "$2"; }
check "frontend image is nginx 1.30 alpine" sh -c "echo '$(img frontend '{.spec.template.spec.containers[0].image}')' | grep -Eq '^(docker.io/(library/)?)?nginx:1\.30(\.[0-9]+)?-alpine$'"
check "backend image is httpd 2.4 alpine from Docker Hub" sh -c "echo '$(img backend '{.spec.template.spec.containers[0].image}')' | grep -Eq '^(docker.io/(library/)?)?httpd:2\.4(\.[0-9]+)?-alpine$'"
check "worker init image is busybox 1.37" sh -c "echo '$(img worker '{.spec.template.spec.initContainers[0].image}')' | grep -Eq '^(docker.io/(library/)?)?busybox:1\.37(\.0)?$'"
for d in frontend backend worker; do check_retry "$d available" 60 deploy_ready t03 $d; done
r=$(tr -d '[:space:]' < "$CKA_ANS/t03-reason.txt" 2>/dev/null || true)
check "answer file has the pull error reason" sh -c "echo '$r' | grep -Eqx 'ImagePullBackOff|ErrImagePull'"
verify_done
