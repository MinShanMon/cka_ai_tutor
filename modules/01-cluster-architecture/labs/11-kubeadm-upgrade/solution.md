# Solution 01-11

`V` is the target version (e.g. `1.37.2`) and `M` its minor (`1.37`).

**Control plane**
```bash
ssh <cp>; sudo -i
sed -i "s#/v1\.[0-9]*/#/v$M/#" /etc/apt/sources.list.d/kubernetes.list
apt-get update && apt-cache madison kubeadm | head -3
apt-mark unhold kubeadm && apt-get install -y kubeadm="$V-*" && apt-mark hold kubeadm
kubeadm version -o short
kubeadm upgrade plan
kubeadm upgrade apply -y v$V
exit; exit
k drain <cp> --ignore-daemonsets
ssh <cp>; sudo -i
apt-mark unhold kubelet kubectl && apt-get install -y kubelet="$V-*" kubectl="$V-*" && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
exit; exit
k uncordon <cp>
```

**Worker**
```bash
ssh <w>; sudo -i
sed -i "s#/v1\.[0-9]*/#/v$M/#" /etc/apt/sources.list.d/kubernetes.list
apt-get update
apt-mark unhold kubeadm && apt-get install -y kubeadm="$V-*" && apt-mark hold kubeadm
kubeadm upgrade node
exit; exit
k drain <w> --ignore-daemonsets --delete-emptydir-data
ssh <w>; sudo -i
apt-mark unhold kubelet kubectl && apt-get install -y kubelet="$V-*" kubectl="$V-*" && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
exit; exit
k uncordon <w>
k get nodes            # VERSION column
```

What `kubeadm upgrade apply` does:
1. Checks that the cluster is healthy.
2. Upgrades the static pod manifests one by one: etcd, apiserver, controller-manager, scheduler.
3. Renews the certificates.
4. Upgrades the CoreDNS and kube-proxy add-ons.

It doesn't touch the kubelet. That's why the separate package upgrade and restart are needed.
