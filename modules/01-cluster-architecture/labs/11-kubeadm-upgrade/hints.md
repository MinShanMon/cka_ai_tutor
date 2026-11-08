## Hint 1
Follow the docs page "Upgrading kubeadm clusters" top to bottom. For a new **minor** version, you first switch the apt repository: edit `/etc/apt/sources.list.d/kubernetes.list` and change `v1.X` in the URL. Then `apt-get update` and `apt-cache madison kubeadm`.

## Hint 2
Control plane order:
1. `apt-mark unhold kubeadm` → install the new kubeadm → `apt-mark hold kubeadm`
2. `kubeadm upgrade plan`, then `kubeadm upgrade apply v<target>`
3. `kubectl drain <cp> --ignore-daemonsets`
4. Unhold, install and hold `kubelet` + `kubectl`
5. `systemctl daemon-reload; systemctl restart kubelet`
6. `kubectl uncordon <cp>`

Workers: the same, except step 2 is `kubeadm upgrade node`.

## Hint 3
```bash
# on each node (root); V=1.37.2 for example, M=1.37
sed -i "s#/v1\.[0-9]*/#/v$M/#" /etc/apt/sources.list.d/kubernetes.list
apt-get update
apt-mark unhold kubeadm && apt-get install -y kubeadm="$V-*" && apt-mark hold kubeadm
kubeadm upgrade apply -y v$V        # control plane   |   kubeadm upgrade node   # worker
# from kubectl machine: kubectl drain <node> --ignore-daemonsets
apt-mark unhold kubelet kubectl && apt-get install -y kubelet="$V-*" kubectl="$V-*" && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
# from kubectl machine: kubectl uncordon <node>
```
