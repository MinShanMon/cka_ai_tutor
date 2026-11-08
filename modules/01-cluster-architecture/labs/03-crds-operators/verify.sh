#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "helm release cert-manager deployed (chart v1.21.3)" "$(helm -n cert-manager list -o json 2>/dev/null | grep -o '"chart":"cert-manager-v[0-9.]*"' | head -1)" '"chart":"cert-manager-v1.21.3"'
check_retry "cert-manager deployments ready" 60 sh -c 'for d in cert-manager cert-manager-webhook cert-manager-cainjector; do [ "$(kubectl -n cert-manager get deploy $d -o jsonpath={.status.readyReplicas})" = 1 ] || exit 1; done'
want=$(kubectl get crd -o jsonpath='{range .items[?(@.spec.group=="cert-manager.io")]}{.metadata.name}{"\n"}{end}' | sort)
check_eq "c03-crds.txt lists exactly the cert-manager.io CRDs" "$(sort "$CKA_ANS/c03-crds.txt" 2>/dev/null | sed '/^$/d')" "$want"
check "ClusterIssuer selfsigned is selfSigned" sh -c "kubectl get clusterissuer selfsigned -o jsonpath='{.spec}' | grep -q selfSigned"
check_retry "Certificate web-cert Ready" 60 sh -c "[ \"\$(kubectl -n c03 get certificate web-cert -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]"
check_eq "web-cert dnsNames" "$(kj -n c03 certificate web-cert '{.spec.dnsNames[*]}')" "web.c03.svc"
check_eq "Secret web-tls created by the operator (type tls)" "$(kj -n c03 secret web-tls '{.type}')" "kubernetes.io/tls"
check_eq "Backup nightly spec" "$(kj -n c03 backup.ops.cka.io nightly '{.spec.schedule}|{.spec.retention}|{.spec.target}')" "0 2 * * *|7|etcd"
verify_done
