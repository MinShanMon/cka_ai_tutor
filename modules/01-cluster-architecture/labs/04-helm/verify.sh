#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
H=$(helm history web -n c04 2>/dev/null)
rev=$(echo "$H" | awk 'NR>1{r=$1} END{print r}')
check "repo podinfo configured" sh -c "helm repo list 2>/dev/null | grep -q 'stefanprodan.github.io/podinfo'"
check "release web has 3+ revisions (install, upgrade, rollback)" test "${rev:-0}" -ge 3
check "revision 2 used chart $PODINFO_CHART_VERSION_NEW" sh -c "echo '$H' | awk '\$1==2' | grep -q 'podinfo-$PODINFO_CHART_VERSION_NEW'"
check "current revision is a rollback to 1 (chart $PODINFO_CHART_VERSION)" sh -c "echo '$H' | tail -1 | grep -q 'podinfo-$PODINFO_CHART_VERSION' && echo '$H' | tail -1 | grep -qi 'rollback to 1'"
check_retry "deployment web-podinfo 2/2 ready" 60 deploy_ready c04 web-podinfo 2
check "ui.message is hello-cka" sh -c "helm get values web -n c04 -o yaml | grep -q 'message: hello-cka'"
check_eq "c04-revision.txt is the current revision" "$(tr -d '[:space:]' < "$CKA_ANS/c04-revision.txt" 2>/dev/null)" "$rev"
check "c04-manifests.yaml is rendered with replicas: 4" grep -q 'replicas: 4' "$CKA_ANS/c04-manifests.yaml"
check "c04-manifests.yaml is chart $PODINFO_CHART_VERSION_NEW" grep -q "podinfo-$PODINFO_CHART_VERSION_NEW" "$CKA_ANS/c04-manifests.yaml"
check_eq "template did not install anything extra (1 release in c04)" "$(helm list -n c04 -q 2>/dev/null | wc -l | tr -d ' ')" "1"
verify_done
