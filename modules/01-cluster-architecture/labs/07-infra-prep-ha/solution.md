# Solution 01-07

On the worker, as root:
```bash
cat <<EOF2 > /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF2
modprobe overlay && modprobe br_netfilter
cat <<EOF2 > /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF2
sysctl --system | tail -3
swapoff -a ; swapon --show                      # no output
grep -v '^\s*#' /etc/fstab | grep swap           # no output
```

HA facts:
```bash
ssh <cp> sudo etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key member list   # 1 line
echo 1 > ~/cka-answers/c07-etcd-members.txt
k -n kube-system get cm kubeadm-config -o jsonpath='{.data.ClusterConfiguration}' | grep controlPlaneEndpoint || echo none
k -n kube-system get pods -l component=etcd -o wide        # etcd-<cp> → stacked
echo stacked > ~/cka-answers/c07-topology.txt
```

HA in one sentence: three control-plane nodes behind a load balancer (`--control-plane-endpoint`), each with a stacked etcd member. That keeps quorum (2 of 3) through one node failure.
