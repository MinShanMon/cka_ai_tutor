#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(kj -n t09 pod multi '{.spec.nodeName}')
errors_only() { grep -q ERROR "$CKA_ANS/t09-errors.log" && ! grep -v ERROR "$CKA_ANS/t09-errors.log" | grep -q .; }
full=$(kj -n t09 pod multi '{.status.containerStatuses[?(@.name=="app")].containerID}' | sed 's#.*://##')
got=$(nexec "$N" 'cat /root/cka-answers/t09-container-id.txt 2>/dev/null' 2>/dev/null | tr -d '[:space:]')
id_ok() { [ ${#got} -ge 12 ] && case "$full" in "$got"*) return 0;; *) return 1;; esac; }
kline=$(nexec "$N" 'cat /root/cka-answers/t09-kubelet.log 2>/dev/null' 2>/dev/null)
kubelet_ok() { echo "$kline" | grep -i 'back-off' | grep -q crasher; }
check "t09-previous.log has the crashed instance's FATAL line" grep -q 'CKA-7731' "$CKA_ANS/t09-previous.log"
check "t09-errors.log has ERROR lines only" errors_only
check "node: t09-container-id.txt matches the app container" id_ok
check "node: t09-kubelet.log has a back-off line for crasher" kubelet_ok
verify_done
