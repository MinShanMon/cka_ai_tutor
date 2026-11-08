# shellcheck shell=bash
# Mock exam engine: loads task types and reads tasks.tsv files.
#   tasks.tsv columns: n  weight  domain(01..05)  context  type  args...
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib.sh"
ML="$CKA_ROOT/mock-exams/lib"
for f in workloads cluster network storage trouble; do source "$ML/$f.sh"; done
PASS_MARK=66                                   # docs/exam-facts.md (LF FAQ)
MOCK_CONTEXTS="cluster1 cluster2 cluster3 cluster4"
DEFERRED_TYPES=" kubeletstopped kubeletconfig schedbroken apiflag "   # break shared infra: set up on demand

# mock_parts <name> <part|full|"">  -> prints part directories (relative to mock-exams/)
mock_parts() {
  case "$1" in
    sprint-*) [ -f "$CKA_ROOT/mock-exams/$1/tasks.tsv" ] && echo "$1" ;;
    mock-*)   case "${2:-}" in full) echo "$1/part-a"; echo "$1/part-b";; part-a|part-b) echo "$1/$2";; *) return 1;; esac ;;
    *) return 1 ;;
  esac
}
tasks() { grep -vE '^\s*(#|$)' "$CKA_ROOT/mock-exams/$1/tasks.tsv"; }
is_deferred() { case "$DEFERRED_TYPES" in *" $1 "*) return 0;; *) return 1;; esac; }
has_fn() { declare -F "$1" >/dev/null; }
domain_name() { domain_of "$1"; }
