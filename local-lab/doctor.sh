#!/usr/bin/env bash
# Health check of the Mac, the VMs and the cluster. Exit 0 = all good.
set -uo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
bad=0
ok()  { printf '  %sOK%s   %s\n' "$G" "$O" "$1"; }
nok() { printf '  %sFAIL%s %s\n' "$R" "$O" "$1"; bad=1; }
wrn() { printf '  %sWARN%s %s\n' "$Y" "$O" "$1"; }
echo "${B}Mac${O}"
f=$(free_gb); [ "$f" -ge 10 ] && ok "free disk ${f} GB" || wrn "free disk only ${f} GB (snapshots grow; keep 10 GB+)"
ok "RAM $(mem_gb) GB, $(sysctl -n hw.ncpu) CPUs, $(sw_vers -productVersion)"
scutil --nc list 2>/dev/null | grep -q '(Connected)' && wrn "a VPN is connected: it can break VM networking (see README)"
echo "${B}VMs${O}"
for n in $NODES; do
  s=$(vm_state "$n"); [ "$s" = Running ] && ok "$n Running $(vm_ip "$n")" || nok "$n state: ${s:-missing}"
done
for n in $NODES; do multipass info "$n.$SNAPSHOT" >/dev/null 2>&1 && ok "snapshot $n.$SNAPSHOT" || wrn "no snapshot $n.$SNAPSHOT"; done
echo "${B}Cluster${O}"
[ -f "$KCFG" ] && ok "kubeconfig $KCFG" || nok "no $KCFG (./kubeconfig.sh)"
if wait_api 5; then ok "API server $(k version 2>/dev/null | sed -n 's/^Server Version: //p')"; else nok "API server unreachable"; fi
k get nodes --no-headers 2>/dev/null | while read -r n st r a v; do [ "$st" = Ready ] && echo "  OK   node $n $v" || echo "  FAIL node $n $st"; done
nr=$(k get pods -A --no-headers 2>/dev/null | grep -vE 'Running|Completed' | grep -c . || true)
[ "$nr" = 0 ] && ok "all pods Running/Completed" || { nok "$nr pods not running:"; k get pods -A --no-headers | grep -vE 'Running|Completed' | head -5 | sed 's/^/        /'; }
k top nodes >/dev/null 2>&1 && ok "metrics-server (kubectl top)" || nok "kubectl top not working"
k get sc local-path >/dev/null 2>&1 && ok "StorageClass local-path" || nok "no local-path StorageClass"
k -n kube-system get ds calico-node >/dev/null 2>&1 && ok "Calico" || nok "Calico missing"
if k run doctor-dns --rm -i --restart=Never --image=busybox:1.37 --command -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1; then ok "cluster DNS"; else nok "cluster DNS lookup failed"; fi
for n in $WORKERS; do vm_sh "$CP_NAME" "timeout 20 su - ubuntu -c 'ssh -o BatchMode=yes -o ConnectTimeout=5 $n true'" >/dev/null 2>&1 && ok "ssh $CP_NAME -> $n" || nok "ssh $CP_NAME -> $n"; done
for n in $NODES; do u=$(vm_sh "$n" "df --output=pcent / | tail -1 | tr -d ' %'" 2>/dev/null); [ "${u:-100}" -lt 85 ] && ok "$n disk ${u}% used" || wrn "$n disk ${u:-?}% used"; done
echo; [ $bad = 0 ] && info "healthy" || warn "problems found (see local-lab/README.md: Troubleshooting)"
exit $bad
