#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "strategy maxSurge=1 maxUnavailable=0" "$(kj -n w01 deploy web '{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}')" "1/0"
check_eq "image nginx:1.31-alpine" "$(kj -n w01 deploy web '{.spec.template.spec.containers[0].image}')" "nginx:1.31-alpine"
check_retry "5/5 ready" 60 deploy_ready w01 web 5
cur=$(kj -n w01 deploy web '{.metadata.annotations.deployment\.kubernetes\.io/revision}')
check "current revision >= 3 (update, bad update, rollback)" test "${cur:-0}" -ge 3
check "a ReplicaSet with nginx:9.99-broken exists (bad release tried)" sh -c "kubectl -n w01 get rs -o jsonpath='{.items[*].spec.template.spec.containers[0].image}' | grep -q 9.99-broken"
check "rollout history shows 'upgrade to 1.31'" sh -c "kubectl -n w01 rollout history deploy/web | grep -q 'upgrade to 1.31'"
check_eq "w01-revision.txt = current revision" "$(tr -d '[:space:]' < "$CKA_ANS/w01-revision.txt" 2>/dev/null)" "$cur"
verify_done
