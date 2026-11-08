#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
M=system:serviceaccount:c02:monitor; A=system:serviceaccount:c02:auditor
can() { kubectl auth can-i "$@" >/dev/null 2>&1; }
cannot() { ! can "$@"; }
check "sa c02/monitor exists" kubectl -n c02 get sa monitor
check "monitor can list nodes" can list nodes --as $M
check "monitor cannot delete nodes" cannot delete nodes --as $M
check_eq "clusterrolebinding monitor-node-viewer" "$(kj clusterrolebinding monitor-node-viewer '{.roleRef.kind}/{.roleRef.name}/{.subjects[0].kind}/{.subjects[0].namespace}/{.subjects[0].name}')" "ClusterRole/node-viewer/ServiceAccount/c02/monitor"
check_eq "deployment monitor uses sa monitor" "$(kj -n c02 deploy monitor '{.spec.template.spec.serviceAccountName}')" "monitor"
check_retry "monitor deployment rolled out" 60 deploy_ready c02 monitor
check_eq "sa auditor automountServiceAccountToken=false" "$(kj -n c02 sa auditor '{.automountServiceAccountToken}')" "false"
check "auditor can list pods in c02-apps" can list pods -n c02-apps --as $A
check "auditor can get deployments in c02-apps" can get deployments -n c02-apps --as $A
check "auditor cannot delete pods in c02-apps" cannot delete pods -n c02-apps --as $A
check "auditor cannot list pods in default" cannot list pods -n default --as $A
check_eq "rolebinding auditor-view uses ClusterRole view" "$(kj -n c02-apps rolebinding auditor-view '{.roleRef.kind}/{.roleRef.name}')" "ClusterRole/view"
check_eq "c02-auditor-default.txt" "$(tr -d '[:space:]' < "$CKA_ANS/c02-auditor-default.txt" 2>/dev/null)" "no"
verify_done
