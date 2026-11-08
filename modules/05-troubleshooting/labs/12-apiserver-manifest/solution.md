# Solution 05-12

```bash
ssh <controlplane>; sudo -i
crictl ps -a --name kube-apiserver
crictl logs $(crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | tail -3
#   Error: unknown flag: --authorization-modes
vim /etc/kubernetes/manifests/kube-apiserver.yaml     # --authorization-mode=Node,RBAC
# wait ~30-60s, new container starts, then:
crictl logs $(crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | grep -i etcd | tail -2
#   ... dial tcp 127.0.0.1:2399: connect: connection refused
grep listen-client /etc/kubernetes/manifests/etcd.yaml   # 2379
vim /etc/kubernetes/manifests/kube-apiserver.yaml     # --etcd-servers=https://127.0.0.1:2379
watch crictl ps --name kube-apiserver
exit; exit
k get nodes
```

How the kubelet handles static pods:
- It reads every file in `staticPodPath` (`/etc/kubernetes/manifests`), **whatever the file is called**. A `kube-apiserver.yaml.bak` left there starts a second, conflicting apiserver.
- It rebuilds the pod when a file changes. There's no `kubectl apply`, and you don't restart the kubelet.
- A pod that fails as soon as it starts shows up in `crictl ps -a` with exit code 1 and an increasing ATTEMPT count.
