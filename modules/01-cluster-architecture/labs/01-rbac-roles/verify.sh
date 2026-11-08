#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
can() { kubectl auth can-i "$@" -n c01 >/dev/null 2>&1; }
cannot() { ! can "$@"; }
check "role pod-reader exists" kubectl -n c01 get role pod-reader
check "jane can list pods" can list pods --as jane
check "jane can get pods/log" can get pods --subresource=log --as jane
check "jane can watch pods" can watch pods --as jane
check "jane cannot delete pods (user alone)" cannot delete pods --as jane
check "jane cannot list secrets" cannot list secrets --as jane
check_eq "rolebinding pod-reader-jane -> Role pod-reader / User jane" "$(kj -n c01 rolebinding pod-reader-jane '{.roleRef.kind}/{.roleRef.name}/{.subjects[0].kind}/{.subjects[0].name}')" "Role/pod-reader/User/jane"
check "group devs can create deployments" can create deployments.apps --as x --as-group devs
check "group devs can patch deployments/scale" can patch deployments.apps --subresource=scale --as x --as-group devs
check "group devs cannot delete pods" cannot delete pods --as x --as-group devs
check_eq "rolebinding devs-deploy -> Group devs" "$(kj -n c01 rolebinding devs-deploy '{.roleRef.name}/{.subjects[0].kind}/{.subjects[0].name}')" "deploy-manager/Group/devs"
check "CSR jane approved" sh -c "kubectl get csr jane -o jsonpath='{.status.conditions[*].type}' | grep -q Approved"
cert_ok() { [ "$(kj csr jane '{.status.certificate}' | base64 --decode 2>/dev/null)" = "$(cat "$CKA_ANS/c01-jane.crt" 2>/dev/null)" ] && openssl x509 -in "$CKA_ANS/c01-jane.crt" -noout -subject 2>/dev/null | grep -q 'CN *= *jane'; }
check "c01-jane.crt is the issued, decoded certificate" cert_ok
check_eq "c01-canidelete.txt" "$(tr -d '[:space:]' < "$CKA_ANS/c01-canidelete.txt" 2>/dev/null)" "no"
verify_done
