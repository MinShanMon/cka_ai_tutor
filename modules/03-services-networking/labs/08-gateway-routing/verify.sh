#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
T="http://$TRAEFIK_SVC"
get() { kubectl -n n08 exec client -- wget -q -O - -T 4 "$@" 2>/dev/null; }
is() { get --header "Host: $1" "${@:3}" "$T$2" | grep -q "Hostname: $( [ -n "${V:-}" ] && echo "$V" )"; }
to() { V="app-$1-"; shift; is "$@"; }
check_eq "split weights v1=80 v2=20" "$(kj -n n08 httproute split '{range .spec.rules[0].backendRefs[*]}{.name}={.weight} {end}')" "app-v1=80 app-v2=20 "
seen=$(for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25; do get --header 'Host: split.cka.test' "$T/" | grep -o 'Hostname: app-v[12]'; done | sort | uniq -c)
check "split: v1 serves the majority of 25 requests" sh -c "echo '$seen' | awk '/app-v1/{a=\$1} /app-v2/{b=\$1} END{exit !(a>(b+0))}'"
check_retry "canary: X-Canary: true -> app-v2" 30 to v2 canary.cka.test / --header 'X-Canary: true'
check "canary: no header -> app-v1" to v1 canary.cka.test /
check_retry "legacy route: /api -> app-v1" 30 to v1 legacy.cka.test /api
check "legacy route: / -> app-v2" to v2 legacy.cka.test /
check "Ingress legacy deleted" sh -c '! kubectl -n n08 get ingress legacy'
check_eq "HTTPRoute legacy attached to gw" "$(kj -n n08 httproute legacy '{.spec.parentRefs[0].name}')" "gw"
verify_done
