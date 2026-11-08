#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "hpa burner targets deploy burner, 1..4" "$(kj -n w08 hpa burner '{.spec.scaleTargetRef.name}/{.spec.minReplicas}/{.spec.maxReplicas}')" "burner/1/4"
check_eq "hpa burner CPU target 50%" "$(kj -n w08 hpa burner '{.spec.metrics[0].resource.target.averageUtilization}')" "50"
check_retry "hpa burner scaled above 1 replica" 150 sh -c "[ \"\$(kubectl -n w08 get hpa burner -o jsonpath='{.status.desiredReplicas}')\" -gt 1 ]"
check_eq "web has cpu request 100m" "$(kj -n w08 deploy web '{.spec.template.spec.containers[0].resources.requests.cpu}')" "100m"
check_eq "hpa web 2..6, CPU 70%" "$(kj -n w08 hpa web '{.spec.minReplicas}/{.spec.maxReplicas}/{.spec.metrics[0].resource.target.averageUtilization}')" "2/6/70"
check_eq "hpa web scaleDown stabilization 30s" "$(kj -n w08 hpa web '{.spec.behavior.scaleDown.stabilizationWindowSeconds}')" "30"
check_retry "hpa web has metrics (not unknown)" 120 sh -c "kubectl -n w08 get hpa web -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}' | grep -q '[0-9]'"
if [ "$(server_minor)" -ge 33 ]; then
  check_eq "resizable: cpu request 150m in spec" "$(kj -n w08 pod resizable '{.spec.containers[0].resources.requests.cpu}')" "150m"
  check_eq "resizable: never restarted" "$(kj -n w08 pod resizable '{.status.containerStatuses[0].restartCount}')" "0"
fi
verify_done
