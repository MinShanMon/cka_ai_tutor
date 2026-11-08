## Hint 1
The commands are on the docs page "Container Runtimes → Install and configure prerequisites": a `cat <<EOF | sudo tee ...` for each file, then `modprobe` and `sysctl --system`. Swap: `swapon --show` must print nothing, and `/etc/fstab` must have no uncommented swap line.

## Hint 2
- **etcd:** as root on the control plane: `etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key member list`
- **Endpoint:** `kubectl -n kube-system get cm kubeadm-config -o yaml | grep -i controlPlaneEndpoint`
- **Topology:** is etcd a static pod in `kube-system` on the control-plane node?

## Hint 3
```bash
printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/k8s.conf; modprobe overlay; modprobe br_netfilter
printf 'net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\nnet.ipv4.ip_forward = 1\n' > /etc/sysctl.d/k8s.conf
sysctl --system
swapoff -a; sed -i '/\sswap\s/ s/^[^#]/#&/' /etc/fstab
```
If etcd runs as pod `etcd-<cp>` in kube-system, the topology is `stacked`.
