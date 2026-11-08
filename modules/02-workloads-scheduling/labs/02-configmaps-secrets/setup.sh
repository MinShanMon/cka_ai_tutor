#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns w02
D="$CKA_WORK/w02"; rm -rf "${D:?}"; mkdir -p "$D"
printf '[server]\nthreads=8\nlog_level=info\n' > "$D/settings.ini"
info "namespace w02 ready; file $D/settings.ini"
