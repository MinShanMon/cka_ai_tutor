#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
ok_dns() { kubectl -n t05 exec "$1" -- nslookup "$2" >/dev/null 2>&1; }
check "kube-dns dns ports target 53" sh -c "[ \"\$(kubectl -n kube-system get svc kube-dns -o jsonpath='{range .spec.ports[?(@.port==53)]}{.targetPort}{\" \"}{end}')\" = '53 53 ' ]"
check "Corefile serves the cluster.local zone" sh -c "kubectl -n kube-system get cm coredns -o jsonpath='{.data.Corefile}' | grep -Eq 'kubernetes[[:space:]]+cluster\.local'"
check_retry "client: nslookup kubernetes.default" 60 ok_dns client kubernetes.default.svc.cluster.local
check_retry "client: http://backend.t05.svc.cluster.local" 20 http_ok t05 client http://backend.t05.svc.cluster.local
check_eq "app uses dnsPolicy ClusterFirst" "$(kj -n t05 deploy app '{.spec.template.spec.dnsPolicy}')" "ClusterFirst"
check_retry "app deployment rolled out" 60 deploy_ready t05 app
check_retry "app: nslookup backend.t05.svc.cluster.local" 30 sh -c "kubectl -n t05 exec deploy/app -- nslookup backend.t05.svc.cluster.local"
check_retry "app: http://backend" 20 sh -c "kubectl -n t05 exec deploy/app -- wget -q -O /dev/null -T 3 http://backend"
verify_done
