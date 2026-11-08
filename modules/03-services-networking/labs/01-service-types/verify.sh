#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
ips=$(kj -n n01 pods -l app=web '{.items[*].status.podIP}')
got=$(tr -d '[:space:]' < "$CKA_ANS/n01-podip.txt" 2>/dev/null)
check "n01-podip.txt is a web pod IP" sh -c "[ -n '$got' ] && echo ' $ips ' | grep -q ' $got '"
check "client reaches that pod IP directly" http_ok n01 client "http://$got:8080/hostname"
check_eq "web-clusterip: ClusterIP 80->8080" "$(kj -n n01 svc web-clusterip '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}')" "ClusterIP/80/8080"
check_retry "web-clusterip works" 20 http_ok n01 client http://web-clusterip/hostname
check_eq "web-nodeport: NodePort 80->8080 nodePort 30180" "$(kj -n n01 svc web-nodeport '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}/{.spec.ports[0].nodePort}')" "NodePort/80/8080/30180"
NODE=$(kj nodes '{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
check_retry "http://<node>:30180 works" 20 http_ok n01 client "http://$NODE:30180/hostname"
check_eq "web-lb: LoadBalancer 8080->8080" "$(kj -n n01 svc web-lb '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}')" "LoadBalancer/8080/8080"
check_eq "n01-lb-nodeport.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n01-lb-nodeport.txt" 2>/dev/null)" "$(kj -n n01 svc web-lb '{.spec.ports[0].nodePort}')"
check_eq "docs: ExternalName kubernetes.io" "$(kj -n n01 svc docs '{.spec.type}/{.spec.externalName}')" "ExternalName/kubernetes.io"
verify_done
