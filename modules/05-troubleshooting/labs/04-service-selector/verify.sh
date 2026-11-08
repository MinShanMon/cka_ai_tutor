#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_retry "web-svc reachable from client" 20 http_ok t04 client http://web-svc
check_retry "api-svc:8080/hostname reachable from client" 20 http_ok t04 client http://api-svc:8080/hostname
check_eq "web-svc port still 80" "$(kj -n t04 svc web-svc '{.spec.ports[0].port}')" "80"
check_eq "api-svc port still 8080" "$(kj -n t04 svc api-svc '{.spec.ports[0].port}')" "8080"
check_eq "web deployment unchanged (2 replicas, label app=web)" "$(kj -n t04 deploy web '{.spec.replicas}/{.spec.template.metadata.labels.app}')" "2/web"
check_eq "api deployment unchanged (port name api)" "$(kj -n t04 deploy api '{.spec.template.spec.containers[0].ports[0].name}')" "api"
eps=$(kubectl -n t04 get endpointslices -l kubernetes.io/service-name=web-svc -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{" "}{end}' 2>/dev/null | wc -w | tr -d ' ')
check_eq "web-svc has 2 endpoints" "$eps" "2"
verify_done
