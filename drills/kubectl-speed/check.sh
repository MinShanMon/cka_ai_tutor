#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../.." && pwd)/scripts/lib.sh"
n="-n drill"
s=$(cat "$CKA_SESSION/drill-start" 2>/dev/null || date +%s); t=$(( $(date +%s) - s ))
check_eq "1 pod p1" "$(kj $n pod p1 '{.spec.containers[0].image}/{.metadata.labels.tier}')" "nginx:1.30-alpine/web"
check_eq "2+10 deploy d1 5 replicas" "$(kj $n deploy d1 '{.spec.replicas}')" "5"
check_eq "3 svc d1-svc 8080->80" "$(kj $n svc d1-svc '{.spec.ports[0].port}/{.spec.ports[0].targetPort}/{.spec.selector.app}')" "8080/80/d1"
check_eq "4 cm c1" "$(kj $n cm c1 '{.data.color}/{.data.size}')" "blue/xl"
check_eq "5 secret s1" "$(kj $n secret s1 '{.data.pass}' | base64 --decode 2>/dev/null)" "hunter2"
check "6 job j1" kubectl $n get job j1
check_eq "7 cronjob cj1" "$(kj $n cronjob cj1 '{.spec.schedule}')" "0 * * * *"
check_eq "8 d1 uses sa1" "$(kj $n deploy d1 '{.spec.template.spec.serviceAccountName}')" "sa1"
check "9 sa1 can list configmaps" kubectl auth can-i list configmaps -n drill --as system:serviceaccount:drill:sa1
check_eq "11 d1 image" "$(kj $n deploy d1 '{.spec.template.spec.containers[0].image}')" "httpd:2.4.69-alpine"
check_eq "12 p1 labels" "$(kj $n pod p1 '{.metadata.labels.tier}/{.metadata.labels.env}')" "web/drill"
check_eq "13 d1 requests" "$(kj $n deploy d1 '{.spec.template.spec.containers[0].resources.requests.cpu}/{.spec.template.spec.containers[0].resources.requests.memory}')" "50m/32Mi"
check_eq "14 p1 ip file" "$(tr -d '[:space:]' < "$CKA_ANS/drill-p1-ip.txt" 2>/dev/null)" "$(kj $n pod p1 '{.status.podIP}')"
check "15 pods file sorted by creation" sh -c "[ \"\$(kubectl -n drill get pods --sort-by=.metadata.creationTimestamp -o custom-columns=N:.metadata.name --no-headers)\" = \"\$(cat '$CKA_ANS/drill-pods.txt')\" ]"
echo "time: $((t/60))m $((t%60))s (target 8m, stretch 6m)"
verify_done
