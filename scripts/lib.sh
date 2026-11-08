# shellcheck shell=bash
# Shared helpers for every cka-tutor script. Bash 3.2 compatible (macOS default).
# Usage at the top of a script:  source "<path>/scripts/lib.sh"

CKA_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CKA_STATE="${CKA_STATE:-$HOME/.cka-tutor}"
CKA_SESSION="$CKA_STATE/session"
mkdir -p "$CKA_SESSION"
# shellcheck source=versions.env
source "$CKA_ROOT/scripts/versions.env"
export PATH="$HOME/.local/bin:$PATH"

if [ -t 1 ]; then
  C_RED=$'\033[31m'; C_GRN=$'\033[32m'; C_YEL=$'\033[33m'; C_BLD=$'\033[1m'; C_OFF=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YEL=""; C_BLD=""; C_OFF=""
fi

info() { printf '%s==>%s %s\n' "$C_BLD" "$C_OFF" "$*"; }
warn() { printf '%sWARN:%s %s\n' "$C_YEL" "$C_OFF" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "$C_RED" "$C_OFF" "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' is required but not installed. $2"; }

# ---------- environment ----------
detect_env() {
  if [ "$(uname -s)" = "Darwin" ]; then echo "local-mac"
  elif [ -f /etc/cka-lab ]; then echo "local-vm"
  else echo "sandbox"; fi
}
cka_env() { if [ -s "$CKA_STATE/env" ]; then cat "$CKA_STATE/env"; else detect_env; fi; }
is_local() { case "$(cka_env)" in local-*) return 0;; *) return 1;; esac; }

# Map `uname -m` to Go/K8s arch names. Optional arg: a raw uname -m value.
cka_arch() {
  case "${1:-$(uname -m)}" in
    x86_64|amd64) echo amd64 ;;
    aarch64|arm64) echo arm64 ;;
    *) die "unsupported CPU architecture: ${1:-$(uname -m)}" ;;
  esac
}
cka_os() { uname -s | tr '[:upper:]' '[:lower:]'; }

# ---------- cluster facts ----------
control_plane_node() {
  kubectl get nodes -l node-role.kubernetes.io/control-plane -o jsonpath='{.items[0].metadata.name}' 2>/dev/null
}
worker_nodes() {
  kubectl get nodes -l '!node-role.kubernetes.io/control-plane' \
    -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null
}
first_worker() { worker_nodes | head -1; }
second_worker() { worker_nodes | sed -n 2p; }
worker_count() { worker_nodes | grep -c . || true; }
# Server version without the leading v, e.g. 1.37.2
server_version() { kubectl version 2>/dev/null | sed -n 's/^Server Version: v//p'; }
server_minor() { server_version | cut -d. -f2; }

# ---------- kubectl helpers ----------
# kj <kubectl get args...> <jsonpath>  -> prints value or empty
kj() {
  local n=$# jp; jp="${!n}"
  kubectl get "${@:1:$((n-1))}" -o "jsonpath=$jp" 2>/dev/null || true
}
# Delete and recreate a namespace so setups are idempotent.
reset_ns() {
  local ns
  for ns in "$@"; do
    if kubectl get ns "$ns" >/dev/null 2>&1; then
      kubectl delete ns "$ns" --wait=true --timeout=120s >/dev/null 2>&1 || warn "namespace $ns still terminating"
    fi
    kubectl create ns "$ns" >/dev/null
    kubectl label ns "$ns" cka-tutor=lab --overwrite >/dev/null
  done
}
# wait_for <seconds> <command...>: retry every 2s until the command succeeds
wait_for() {
  local secs="$1"; shift
  local end=$(( $(date +%s) + secs ))
  until "$@" >/dev/null 2>&1; do
    [ "$(date +%s)" -ge "$end" ] && return 1
    sleep 2
  done
}
wait_deploy() { # ns name [timeout]
  kubectl -n "$1" rollout status deploy/"$2" --timeout="${3:-120}s" >/dev/null
}
pods_ready() { # ns selector -> succeeds when >=1 pod and all Ready
  local s
  s=$(kubectl -n "$1" get pods -l "$2" -o jsonpath='{range .items[*]}{.status.conditions[?(@.type=="Ready")].status}{" "}{end}' 2>/dev/null)
  [ -n "$s" ] && ! echo "$s" | grep -q False
}
# Run a command on a node (kubelet, static pods, etcd). See scripts/node-exec.sh.
nexec() { "$CKA_ROOT/scripts/node-exec.sh" "$@"; }

# Long-running client pod for in-cluster HTTP/DNS checks (fast verify, no pod start per check)
ensure_client() { # ns [name] [labels]
  local ns="$1" name="${2:-client}" labels="${3:-app=client}"
  kubectl -n "$ns" get pod "$name" >/dev/null 2>&1 || \
    kubectl -n "$ns" run "$name" --image="$IMG_BUSYBOX" --labels="$labels" --restart=Never -- sleep 86400 >/dev/null
  kubectl -n "$ns" wait --for=condition=Ready pod/"$name" --timeout=90s >/dev/null
}
# http_ok ns pod url [extra wget args]  -> succeeds if the GET returns 2xx
http_ok() { local ns="$1" pod="$2" url="$3"; shift 3; kubectl -n "$ns" exec "$pod" -- wget -q -O /dev/null -T 3 "$@" "$url" >/dev/null 2>&1; }
http_get() { local ns="$1" pod="$2" url="$3"; shift 3; kubectl -n "$ns" exec "$pod" -- wget -q -O - -T 3 "$@" "$url" 2>/dev/null || true; }

# ---------- verify helpers ----------
_V_PASS=0; _V_FAIL=0
pass() { _V_PASS=$((_V_PASS+1)); printf '%sPASS%s: %s\n' "$C_GRN" "$C_OFF" "$1"; }
fail() { _V_FAIL=$((_V_FAIL+1)); printf '%sFAIL%s: %s\n' "$C_RED" "$C_OFF" "$1"; }
# check "description" command...   (command success = PASS)
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then pass "$d"; else fail "$d"; fi; }
# check_eq "description" actual expected
check_eq() {
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (got '${2}', want '${3}')"; fi
}
# check_retry "description" seconds command...  (for state that takes a moment to settle)
check_retry() { local d="$1" s="$2"; shift 2; if wait_for "$s" "$@"; then pass "$d"; else fail "$d"; fi; }
verify_done() {
  local total=$((_V_PASS+_V_FAIL))
  if [ "$_V_FAIL" -eq 0 ] && [ "$total" -gt 0 ]; then
    printf '%sRESULT: PASS (%d/%d)%s\n' "$C_GRN$C_BLD" "$_V_PASS" "$total" "$C_OFF"; exit 0
  else
    printf '%sRESULT: FAIL (%d/%d)%s\n' "$C_RED$C_BLD" "$_V_PASS" "$total" "$C_OFF"; exit 1
  fi
}

# ---------- labs index ----------
# scripts/labs.tsv columns: session  key(module/lab)  minutes  domain  destructive(y/n)  title
labs_tsv() { grep -v '^#' "$CKA_ROOT/scripts/labs.tsv"; }
# resolve_lab <module> <lab>  ->  prints "modules/<mod>/labs/<lab>" (relative to CKA_ROOT)
resolve_lab() {
  local m="$1" l="$2" md ld
  case "$l" in [0-9]) l="0$l";; esac
  case "$m" in [0-9]) m="0$m";; esac
  md=$(cd "$CKA_ROOT/modules" && ls -d "$m"* 2>/dev/null | head -1)
  [ -n "$md" ] || md=$(cd "$CKA_ROOT/modules" && ls -d *"$m"* 2>/dev/null | head -1)
  [ -n "$md" ] || die "no module matching '$1' (try: $(cd "$CKA_ROOT/modules" && ls | tr '\n' ' '))"
  ld=$(cd "$CKA_ROOT/modules/$md/labs" && ls -d "$l"* 2>/dev/null | head -1)
  [ -n "$ld" ] || die "no lab '$2' in $md (try: $(cd "$CKA_ROOT/modules/$md/labs" && ls | tr '\n' ' '))"
  echo "modules/$md/labs/$ld"
}
lab_key() { echo "$1" | sed 's#^modules/##; s#/labs/#/#'; }   # modules/05-x/labs/03-y -> 05-x/03-y
domain_of() {
  case "$1" in
    01*) echo "Cluster Architecture";; 02*) echo "Workloads & Scheduling";;
    03*) echo "Services & Networking";; 04*) echo "Storage";; 05*) echo "Troubleshooting";;
    *) echo "Other";;
  esac
}

# ---------- lab helpers ----------
# Answer files (exam-style "write X to file Y") live here, on the machine you run verify from.
CKA_ANS="${CKA_ANS:-$HOME/cka-answers}"
mkdir -p "$CKA_ANS"
# deploy_ready ns name [replicas]  -> all desired replicas ready (and >= 1)
deploy_ready() {
  local want ready
  want=$(kj -n "$1" deploy "$2" '{.spec.replicas}'); ready=$(kj -n "$1" deploy "$2" '{.status.readyReplicas}')
  [ -n "$want" ] && [ "$want" -ge 1 ] && [ "${ready:-0}" = "$want" ] && { [ -z "${3:-}" ] || [ "$want" = "$3" ]; }
}
node_ready() { [ "$(kj node "$1" '{.status.conditions[?(@.type=="Ready")].status}')" = "True" ]; }
api_up() { kubectl get --raw=/readyz --request-timeout=5s >/dev/null 2>&1; }
# Backups of node files changed by destructive labs live on the node in /root/cka-tutor-backup/<lab>/
BACKUP_DIR=/root/cka-tutor-backup
# Working files that labs hand you (CSR keys, kustomize dirs, ...) live here.
CKA_WORK="${CKA_WORK:-$HOME/cka-labs}"
mkdir -p "$CKA_WORK"
# curl client pod (TLS/SNI tests): ensure_curl ns
ensure_curl() {
  kubectl -n "$1" get pod curl >/dev/null 2>&1 || \
    kubectl -n "$1" run curl --image="$IMG_CURL" --restart=Never --command -- sleep 86400 >/dev/null
  kubectl -n "$1" wait --for=condition=Ready pod/curl --timeout=90s >/dev/null
}
TRAEFIK_SVC="traefik.traefik.svc.cluster.local"
# via_traefik ns pod host path  -> body of http://<traefik>/path with Host header (client pod = busybox)
via_traefik() { kubectl -n "$1" exec "$2" -- wget -q -O - -T 4 --header "Host: $3" "http://$TRAEFIK_SVC${4:-/}" 2>/dev/null || true; }
