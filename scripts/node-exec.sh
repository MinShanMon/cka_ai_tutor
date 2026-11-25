#!/usr/bin/env bash
# Run a shell command as root on a cluster node, in any environment.
#   ./scripts/node-exec.sh <node> '<command>'
#   ./scripts/node-exec.sh <node> - < script.sh      (command from stdin)
# local-mac : multipass exec / limactl shell into the VM
# local-vm, sandbox : runs locally if <node> is this host, otherwise ssh <node>
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"

[ $# -ge 2 ] || die "usage: node-exec.sh <node> '<command>' | -"
node="$1"; shift
if [ "$1" = "-" ]; then cmd="$(cat)"; else cmd="$*"; fi

vmtool() {
  if [ -s "$CKA_STATE/vmtool" ]; then cat "$CKA_STATE/vmtool"
  elif command -v multipass >/dev/null 2>&1 && multipass info "$node" >/dev/null 2>&1; then echo multipass
  elif command -v limactl >/dev/null 2>&1; then echo lima
  else die "no multipass or limactl found on this Mac"; fi
}

case "$(cka_env)" in
  local-mac)
    case "$(vmtool)" in
      multipass) multipass exec -d / "$node" -- sudo bash -s <<<"$cmd" ;;
      lima)      limactl shell "$node" sudo bash -s <<<"$cmd" ;;
    esac ;;
  *)
    short="$(hostname -s 2>/dev/null || hostname)"
    if [ "$node" = "$short" ] || [ "$node" = "$(hostname)" ]; then
      if [ "$(id -u)" -eq 0 ]; then bash -s <<<"$cmd"; else sudo bash -s <<<"$cmd"; fi
    else
      ssh -T -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
          -o BatchMode=yes -o ConnectTimeout=8 "$node" 'if [ "$(id -u)" -eq 0 ]; then bash -s; else sudo bash -s; fi' <<<"$cmd"
    fi ;;
esac
