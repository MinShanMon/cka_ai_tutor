#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/netpol-check.sh"
reset_ns n05-app n05-mon n05-data n05-other
ah() { # ns name labels port
  kubectl -n "$1" run "$2" --image="$IMG_AGNHOST" --labels="$3" --port="$4" -- netexec --http-port="$4" >/dev/null
}
ah n05-app backend app=backend 8080;   kubectl -n n05-app expose pod backend --port=8080 >/dev/null
ah n05-data db app=db 5432;            kubectl -n n05-data expose pod db --port=5432 >/dev/null
ah n05-other web app=web 80;           kubectl -n n05-other expose pod web --port=80 >/dev/null
ah n05-mon scraper role=scraper 9090
ah n05-mon grafana role=dashboard 3000
ah n05-other intruder role=scraper 9090
for p in n05-app/backend n05-data/db n05-other/web n05-mon/scraper n05-mon/grafana n05-other/intruder; do
  kubectl -n "${p%/*}" wait --for=condition=Ready pod/"${p#*/}" --timeout=90s >/dev/null
done
info "namespaces n05-app, n05-mon, n05-data, n05-other ready"
