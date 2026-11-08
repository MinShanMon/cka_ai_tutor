#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../.." && pwd)/scripts/lib.sh"
reset_ns drill; rm -f "${CKA_ANS:?}"/drill-*
date +%s > "$CKA_SESSION/drill-start"
info "namespace drill is empty. Clock is running: open drills/kubectl-speed/README.md"
