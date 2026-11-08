#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
c='{.spec.template.spec.containers[0]'
check_eq "web readinessProbe httpGet / :80 every 5s" "$(kj -n w03 deploy web "$c.readinessProbe.httpGet.path}:$c.readinessProbe.httpGet.port}/$c.readinessProbe.periodSeconds}")" "/:80/5"
check_eq "web livenessProbe tcpSocket :80 every 10s" "$(kj -n w03 deploy web "$c.livenessProbe.tcpSocket.port}/$c.livenessProbe.periodSeconds}")" "80/10"
check_retry "web 2/2 ready" 60 deploy_ready w03 web 2
check_eq "slow livenessProbe unchanged" "$(kj -n w03 deploy slow "$c.livenessProbe.tcpSocket.port}/$c.livenessProbe.periodSeconds}/$c.livenessProbe.failureThreshold}")" "8080/5/2"
sp=$(kj -n w03 deploy slow "$c.startupProbe.periodSeconds} $c.startupProbe.failureThreshold}")
check "slow startupProbe allows >= 30s and <= 60s+" sh -c "set -- $sp; [ \$((\${1:-0} * \${2:-0})) -ge 30 ]"
check_retry "slow 1/1 ready" 90 deploy_ready w03 slow 1
r1=$(kj -n w03 pods -l app=slow '{.items[0].status.containerStatuses[0].restartCount}'); sleep 12
check_eq "slow stopped restarting" "$(kj -n w03 pods -l app=slow '{.items[0].status.containerStatuses[0].restartCount}')" "$r1"
check_eq "pod once restartPolicy OnFailure" "$(kj -n w03 pod once '{.spec.restartPolicy}')" "OnFailure"
check_retry "pod once was retried by the kubelet" 40 sh -c "[ \"\$(kubectl -n w03 get pod once -o jsonpath='{.status.containerStatuses[0].restartCount}')\" -ge 1 ]"
verify_done
