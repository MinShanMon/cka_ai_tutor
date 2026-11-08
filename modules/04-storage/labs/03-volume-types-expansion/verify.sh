#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "shared: emptyDir Memory 64Mi" "$(kj -n s03 pod shared '{.spec.volumes[?(@.emptyDir)].emptyDir.medium}/{.spec.volumes[?(@.emptyDir)].emptyDir.sizeLimit}')" "Memory/64Mi"
check_eq "shared: containers writer + reader" "$(kj -n s03 pod shared '{.spec.containers[*].name}')" "writer reader"
check_retry "reader sees writer's lines" 30 sh -c "kubectl -n s03 logs shared -c reader | grep -q ."
check "bundle: one projected volume" sh -c "kubectl -n s03 get pod bundle -o jsonpath='{.spec.volumes[*].projected}' | grep -q sources"
check_retry "bundle: /etc/bundle/app.conf from ConfigMap" 30 sh -c "kubectl -n s03 exec bundle -- cat /etc/bundle/app.conf | grep -q mode=prod"
check "bundle: /etc/bundle/token from Secret" sh -c "kubectl -n s03 exec bundle -- cat /etc/bundle/token | grep -q abc123"
check "bundle: /etc/bundle/labels has tier=backend" sh -c "kubectl -n s03 exec bundle -- cat /etc/bundle/labels | grep -q 'tier=\"backend\"'"
check_eq "sc growable allows expansion" "$(kj sc growable '{.allowVolumeExpansion}')" "true"
check_eq "pvc grow requests 200Mi" "$(kj -n s03 pvc grow '{.spec.resources.requests.storage}')" "200Mi"
verify_done
