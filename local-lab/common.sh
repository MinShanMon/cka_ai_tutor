# shellcheck shell=bash
# Shared helpers for local-lab/*.sh (macOS bash 3.2 compatible).
LL="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$LL/.." && pwd)"
source "$LL/config.env"
STATE="$LL/.state"; mkdir -p "$STATE"
KCFG="$HOME/.kube/cka-lab"
NODES="$CP_NAME $WORKERS"
if [ -t 1 ]; then B=$'\033[1m'; R=$'\033[31m'; G=$'\033[32m'; Y=$'\033[33m'; O=$'\033[0m'; else B=""; R=""; G=""; Y=""; O=""; fi
info() { printf '%s==>%s %s\n' "$B" "$O" "$*"; }
warn() { printf '%sWARN:%s %s\n' "$Y" "$O" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "$R" "$O" "$*" >&2; exit 1; }
[ "$(uname -s)" = Darwin ] || die "local-lab scripts run on the Mac host"

need_tool() {
  case "$VM_TOOL" in
    multipass) command -v multipass >/dev/null || die "multipass not installed (brew install --cask multipass)";;
    lima) command -v limactl >/dev/null || die "lima not installed (brew install lima)";;
    *) die "VM_TOOL must be multipass or lima";;
  esac
}
vm_exists() { case "$VM_TOOL" in multipass) multipass info "$1" >/dev/null 2>&1;; lima) limactl list -q 2>/dev/null | grep -qx "$1";; esac; }
vm_state() { case "$VM_TOOL" in
  multipass) multipass info "$1" 2>/dev/null | awk '/^State:/{print $2}';;
  lima) limactl list --format '{{.Status}}' "$1" 2>/dev/null;; esac; }
vm_ip() { case "$VM_TOOL" in
  multipass) multipass info "$1" 2>/dev/null | awk '/^IPv4:/ && $2 ~ /^[0-9]+\./{print $2; exit}';;
  lima) limactl shell "$1" -- hostname -I 2>/dev/null | awk '{print $1}';; esac; }
# vm_sh <vm> <script...>   (runs as root via stdin)
# -d /: otherwise multipass cd's into the host cwd's mount path (e.g. ~/cka-tutor/local-lab), which fails
# right after a VM restart while the mount is still coming up.
vm_sh() { local n="$1"; shift; case "$VM_TOOL" in
  multipass) multipass exec -d / "$n" -- sudo bash -s <<<"$*";;
  lima) limactl shell "$n" sudo bash -s <<<"$*";; esac; }
# sync_hosts: write every node's current IP into /etc/hosts on every node. Also into cloud-init's hosts
# template, so VMs that still have manage_etc_hosts on (built before that fix) keep the entries on reboot.
sync_hosts() {
  local h="" n
  for n in $NODES; do h="$h$(vm_ip "$n") $n\n"; done
  for n in $NODES; do vm_sh "$n" "for f in /etc/hosts /etc/cloud/templates/hosts.debian.tmpl; do [ -f \$f ] || continue; sed -i -e '/ cka-/d' -e '/^127\.0\.1\.1 /d' \$f; printf '$h' >> \$f; done"; done
}
vm_stop()  { case "$VM_TOOL" in multipass) multipass stop "$@";; lima) for n in "$@"; do limactl stop "$n"; done;; esac; }
vm_start() { case "$VM_TOOL" in multipass) multipass start "$@";; lima) for n in "$@"; do limactl start "$n"; done;; esac; }
free_gb() { df -g "$HOME" | awk 'NR==2{print $4}'; }
mem_gb() { echo $(( $(sysctl -n hw.memsize) / 1073741824 )); }
k() { KUBECONFIG="$KCFG" kubectl "$@"; }
wait_api() { local i=0; until k get --raw=/readyz --request-timeout=5s >/dev/null 2>&1; do i=$((i+1)); [ $i -gt "${1:-90}" ] && return 1; sleep 2; done; }
wait_nodes_ready() {
  local i=0
  until [ "$(k get nodes --no-headers 2>/dev/null | awk '$2=="Ready"' | grep -c .)" -eq "$(echo $NODES | wc -w | tr -d ' ')" ]; do
    i=$((i+1)); [ $i -gt "${1:-150}" ] && return 1; sleep 2
  done
}
