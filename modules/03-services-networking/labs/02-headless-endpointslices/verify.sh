#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "svc db is headless with selector app=db" "$(kj -n n02 svc db '{.spec.clusterIP}/{.spec.selector.app}')" "None/db"
check_retry "db-0.db.n02.svc.cluster.local resolves" 30 sh -c "kubectl -n n02 exec client -- nslookup db-0.db.n02.svc.cluster.local"
ready=$(kubectl -n n02 get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.conditions.ready}{"\n"}{end}' 2>/dev/null | grep -c true)
check_eq "n02-ready.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n02-ready.txt" 2>/dev/null)" "$ready"
check_eq "svc legacy has no selector" "$(kj -n n02 svc legacy '{.spec.selector}')" ""
check_eq "EndpointSlice legacy-1 points to legacy-backend" "$(kj -n n02 endpointslice legacy-1 '{.metadata.labels.kubernetes\.io/service-name}/{.endpoints[0].addresses[0]}')" "legacy/$(kj -n n02 pod legacy-backend '{.status.podIP}')"
check_retry "http://legacy works from client" 20 http_ok n02 client http://legacy
verify_done
