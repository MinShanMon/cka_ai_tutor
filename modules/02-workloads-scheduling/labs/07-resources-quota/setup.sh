#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns w07
rm -f "${CKA_ANS:?}"/w07-*
info "namespace w07 is empty"
