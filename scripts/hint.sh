#!/usr/bin/env bash
# Show one hint level (1 = where to look, 2 = what is wrong, 3 = near-solution).
#   hint.sh <module> <lab> <1|2|3>
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
[ $# -eq 3 ] || die "usage: hint.sh <module> <lab> <1|2|3>"
LAB=$(resolve_lab "$1" "$2")
awk -v n="$3" '/^## Hint /{p=($3==n)} p' "$CKA_ROOT/$LAB/hints.md"
echo "$(lab_key "$LAB") hint $3" >> "$CKA_SESSION/hints"
