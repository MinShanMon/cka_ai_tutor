#!/usr/bin/env bash
# Create the local CKA lab: 1 control plane + 2 workers, kubeadm, Calico, metrics-server, local-path.
#   ./up.sh            (~10-15 min on an M1 Pro, mostly downloads)
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_tool
[ "$VM_TOOL" = multipass ] || die "VM creation is implemented for Multipass (works on this Mac). See README 'Lima fallback'."
T0=$(date +%s)

# ---- pre-flight ----
for n in $NODES; do vm_exists "$n" && die "VM $n already exists. Use ./doctor.sh, or ./down.sh first."; done
m=$(mem_gb); f=$(free_gb)
info "Mac: $(sysctl -n machdep.cpu.brand_string), ${m} GB RAM, ${f} GB free disk"
[ "$m" -le 16 ] && [ "$W_MEM" != "2G" ] && warn "16 GB RAM: set W_MEM=2G in config.env"
[ "$m" -le 16 ] && warn "16 GB RAM: workers get $W_MEM each. Close heavy apps (browsers, IDEs) while the lab runs."
[ "$f" -lt 25 ] && die "only ${f} GB free; need ~25 GB (3 VMs + snapshot). Free disk space first."
command -v kubectl >/dev/null || die "kubectl not installed on the Mac (brew install kubectl)"

# ---- ssh key shared by all nodes (exam-style 'ssh cka-w1') ----
[ -f "$STATE/id_ed25519" ] || ssh-keygen -q -t ed25519 -N '' -C cka-lab -f "$STATE/id_ed25519"
pub=$(cat "$STATE/id_ed25519.pub"); key=$(base64 < "$STATE/id_ed25519" | tr -d '\n')
sed -e "s#__K8S_MINOR__#$K8S_VERSION#g" -e "s#__SSH_PUB__#$pub#" -e "s#__SSH_KEY_B64__#$key#" \
  "$LL/cloud-init/node.yaml.tmpl" > "$STATE/node.yaml"

# ---- VMs (staggered) ----
# Launching all VMs at the same instant makes multipassd hand out the SAME MAC to each (one IP, exec hits the
# wrong VM, TCP resets on image pulls). Start the next VM only once the previous one has its own IP;
# cloud-init still runs on all of them in parallel.
info "launching $NODES (Ubuntu $UBUNTU_IMAGE, Kubernetes $K8S_VERSION)"
for n in $NODES; do
  if [ "$n" = "$CP_NAME" ]; then c=$CP_CPUS; mem=$CP_MEM; else c=$W_CPUS; mem=$W_MEM; fi
  multipass launch "$UBUNTU_IMAGE" -n "$n" -c "$c" -m "$mem" -d "$DISK" --cloud-init "$STATE/node.yaml" --timeout 1200 >"$STATE/launch-$n.log" 2>&1 &
  i=0; until [ -n "$(vm_ip "$n")" ]; do i=$((i+1)); [ $i -gt 120 ] && die "$n got no IP after 10 min: see $STATE/launch-$n.log"; sleep 5; done
  info "$n up at $(vm_ip "$n")"
done
wait || true
for n in $NODES; do vm_exists "$n" || die "launch of $n failed: see $STATE/launch-$n.log"; done
ips=$(for n in $NODES; do vm_ip "$n"; done)
[ "$(echo "$ips" | sort -u | grep -c .)" -eq "$(echo $NODES | wc -w | tr -d ' ')" ] \
  || die "VMs share an IP (duplicate MAC from Multipass): $(echo $ips). Run ./down.sh -y && ./up.sh"
info "waiting for cloud-init on all nodes"
# Poll instead of 'cloud-init status --wait' (that can hang forever, e.g. after the Mac sleeps). Max ~20 min per node.
for n in $NODES; do
  i=0
  while :; do
    s=$(multipass exec -d / "$n" -- cloud-init status 2>/dev/null | awk '/^status:/{print $2}') || true
    case "$s" in
      done) break;;
      error|degraded) die "cloud-init failed on $n: multipass exec $n -- cloud-init status --long   (then ./down.sh -y && ./up.sh)";;
    esac
    i=$((i+1)); [ $i -gt 120 ] && die "cloud-init on $n still '${s:-unknown}' after 20 min (multipass exec $n -- sudo tail -50 /var/log/cloud-init-output.log)"
    sleep 10
  done
done
for n in $NODES; do
  vm_sh "$n" 'command -v kubeadm >/dev/null && systemctl is-active -q containerd' || die "node prep failed on $n (multipass exec $n -- sudo cat /var/log/cloud-init-output.log)"
  vm_sh "$n" 'test ! -f /etc/cka-lab.warn' || warn "$n: $(vm_sh "$n" 'cat /etc/cka-lab.warn')"
done

# ---- /etc/hosts so nodes can 'ssh cka-w1' ----
sync_hosts

# ---- kubeadm init ----
CPIP=$(vm_ip "$CP_NAME")
info "kubeadm init on $CP_NAME ($CPIP)"
vm_sh "$CP_NAME" "kubeadm init --pod-network-cidr=$POD_CIDR --apiserver-advertise-address=$CPIP --apiserver-cert-extra-sans=$CPIP,$CP_NAME --node-name=$CP_NAME > /root/kubeadm-init.log 2>&1 || { tail -30 /root/kubeadm-init.log; exit 1; }
mkdir -p /home/ubuntu/.kube /root/.kube; cp /etc/kubernetes/admin.conf /home/ubuntu/.kube/config; cp /etc/kubernetes/admin.conf /root/.kube/config; chown -R ubuntu:ubuntu /home/ubuntu/.kube"
"$LL/kubeconfig.sh" >/dev/null

# ---- CNI: Calico (NetworkPolicy support, multi-arch) ----
info "installing Calico $CALICO_VERSION (pod CIDR $POD_CIDR)"
curl -fsSL "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml" \
  | sed -e 's|# - name: CALICO_IPV4POOL_CIDR|- name: CALICO_IPV4POOL_CIDR|' -e "s|#   value: \"192.168.0.0/16\"|  value: \"$POD_CIDR\"|" > "$STATE/calico.yaml"
grep -q "value: \"$POD_CIDR\"" "$STATE/calico.yaml" || die "could not set CALICO_IPV4POOL_CIDR in calico.yaml"
k apply -f "$STATE/calico.yaml" >/dev/null

# ---- join workers ----
JOIN=$(vm_sh "$CP_NAME" 'kubeadm token create --print-join-command' | tail -1)
for w in $WORKERS; do
  info "joining $w"
  vm_sh "$w" "$JOIN --node-name=$w > /root/kubeadm-join.log 2>&1 || { tail -20 /root/kubeadm-join.log; exit 1; }"
done
info "waiting for all nodes Ready"
wait_nodes_ready 200 || die "nodes not Ready (k get nodes; k -n kube-system get pods)"

# ---- add-ons + tools (reuse the repo's pinned installers) ----
export KUBECONFIG="$KCFG"
echo multipass > "$HOME/.cka-tutor/vmtool" 2>/dev/null || { mkdir -p "$HOME/.cka-tutor"; echo multipass > "$HOME/.cka-tutor/vmtool"; }
echo local-mac > "$HOME/.cka-tutor/env"
"$REPO/scripts/components/metrics-server.sh"
"$REPO/scripts/components/local-path.sh"
"$REPO/scripts/components/node-tools.sh" "$CP_NAME" >/dev/null
for w in $WORKERS; do "$REPO/scripts/components/node-tools.sh" "$w" >/dev/null; done

# ---- repo inside the control plane (practise from the node like in the exam) ----
if multipass mount "$REPO" "$CP_NAME:/home/ubuntu/cka-tutor" >/dev/null 2>&1; then info "repo mounted at $CP_NAME:/home/ubuntu/cka-tutor"
else warn "could not mount the repo into $CP_NAME (multipass mounts disabled?). Inside the VM: git clone it instead."; fi

info "cluster ready in $(( ($(date +%s) - T0) / 60 )) min"
k get nodes -o wide
cat <<TXT

Next:
  export KUBECONFIG=$KCFG
  ./doctor.sh            # health check
  ./snapshot.sh          # save the clean state (stops VMs briefly)
  multipass shell $CP_NAME   # practise from inside the control plane (k, completion, ssh cka-w1 work)
TXT
