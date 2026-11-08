#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
hit() { via_traefik n07 client "$1" / | grep -q "Hostname: $2-"; }
acc() { [ "$(kj -n "$1" httproute "$2" '{.status.parents[0].conditions[?(@.type=="Accepted")].status}')" = True ]; }
check_eq "n07-controller.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n07-controller.txt" 2>/dev/null)" "$(kj gatewayclass traefik '{.spec.controllerName}')"
check_eq "gateway web-gw: class traefik, listener http/HTTP/8000" "$(kj -n n07 gateway web-gw '{.spec.gatewayClassName}/{.spec.listeners[0].name}/{.spec.listeners[0].protocol}/{.spec.listeners[0].port}')" "traefik/http/HTTP/8000"
check_eq "listener allows routes by Selector" "$(kj -n n07 gateway web-gw '{.spec.listeners[0].allowedRoutes.namespaces.from}')" "Selector"
check_retry "gateway web-gw Programmed" 60 sh -c "[ \"\$(kubectl -n n07 get gateway web-gw -o jsonpath='{.status.conditions[?(@.type==\"Programmed\")].status}')\" = True ]"
check_retry "app-route Accepted" 30 acc n07 app-route
check_retry "store-route (n07-team) Accepted" 30 acc n07-team store-route
check_retry "app.gw.cka.test -> app" 30 hit app.gw.cka.test app
check_retry "store.gw.cka.test -> store (cross-namespace)" 30 hit store.gw.cka.test store
verify_done
