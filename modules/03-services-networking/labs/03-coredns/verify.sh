#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
ns() { kubectl -n n03 exec client -- nslookup "$1" 2>/dev/null; }
reg() { ns registry.cka.local | grep -q '10\.10\.10\.10'; }
api() { ns api.internal | grep -q "$(kj -n n03 svc web '{.spec.clusterIP}')"; }
check_retry "registry.cka.local -> 10.10.10.10" 60 reg
check_retry "api.internal -> ClusterIP of web.n03" 60 api
check_retry "kubernetes.default still resolves" 20 sh -c "kubectl -n n03 exec client -- nslookup kubernetes.default.svc.cluster.local"
check "Corefile uses fallthrough in hosts" sh -c "kubectl -n kube-system get cm coredns -o jsonpath='{.data.Corefile}' | grep -q fallthrough"
check_eq "pod dns-tuned: ClusterFirst + ndots 2" "$(kj -n n03 pod dns-tuned '{.spec.dnsPolicy}/{.spec.dnsConfig.options[?(@.name=="ndots")].value}')" "ClusterFirst/2"
check_retry "dns-tuned resolv.conf has ndots:2" 30 sh -c "kubectl -n n03 exec dns-tuned -- cat /etc/resolv.conf | grep -q 'ndots:2'"
check_eq "n03-svc-fqdn.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n03-svc-fqdn.txt" 2>/dev/null | sed 's/\.$//')" "web.n03.svc.cluster.local"
check_eq "n03-pod-a.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n03-pod-a.txt" 2>/dev/null | sed 's/\.$//')" "$(kj -n n03 pod client '{.status.podIP}' | tr . -).n03.pod.cluster.local"
verify_done
