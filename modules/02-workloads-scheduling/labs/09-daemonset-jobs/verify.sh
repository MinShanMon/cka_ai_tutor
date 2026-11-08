#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
nodes=$(kubectl get nodes --no-headers | grep -c .)
check_eq "node-agent desired = number of nodes ($nodes)" "$(kj -n w09 ds node-agent '{.status.desiredNumberScheduled}')" "$nodes"
check_retry "node-agent ready on all nodes" 60 sh -c "[ \"\$(kubectl -n w09 get ds node-agent -o jsonpath='{.status.numberReady}')\" = $nodes ]"
check_eq "job batch: completions 5, parallelism 2, backoffLimit 2, ttl 600" "$(kj -n w09 job batch '{.spec.completions}/{.spec.parallelism}/{.spec.backoffLimit}/{.spec.ttlSecondsAfterFinished}')" "5/2/2/600"
check_retry "job batch succeeded 5 times" 120 sh -c "[ \"\$(kubectl -n w09 get job batch -o jsonpath='{.status.succeeded}')\" = 5 ]"
check "job batch output is 42" sh -c "kubectl -n w09 logs job/batch | grep -qx 42"
check_eq "cronjob reporter schedule" "$(kj -n w09 cronjob reporter '{.spec.schedule}')" "*/5 * * * *"
check_eq "cronjob history 2/1, concurrency Forbid" "$(kj -n w09 cronjob reporter '{.spec.successfulJobsHistoryLimit}/{.spec.failedJobsHistoryLimit}/{.spec.concurrencyPolicy}')" "2/1/Forbid"
check_eq "job reporter-manual created from the cronjob" "$(kj -n w09 job reporter-manual '{.metadata.annotations.cronjob\.kubernetes\.io/instantiate}')" "manual"
check_retry "job reporter-manual Complete" 90 sh -c "[ \"\$(kubectl -n w09 get job reporter-manual -o jsonpath='{.status.succeeded}')\" = 1 ]"
verify_done
