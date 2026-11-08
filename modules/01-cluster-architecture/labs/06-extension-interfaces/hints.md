## Hint 1
- **Runtime:** `kubectl get nodes -o wide`, CONTAINER-RUNTIME column.
- **Pod CIDR:** `kubectl -n kube-system get cm kubeadm-config -o yaml`.
- **CSI:** `kubectl get csidrivers`.

## Hint 2
On the node:
- `grep -i containerRuntimeEndpoint /var/lib/kubelet/config.yaml` and `cat /var/lib/kubelet/kubeadm-flags.env` show the CRI socket. `crictl info` / `cat /etc/crictl.yaml` confirm it.
- The CNI config directory is `/etc/cni/net.d/`. The plugin binaries are in `/opt/cni/bin/`.

## Hint 3
```bash
k get node <cp> -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}' > ~/cka-answers/c06-runtime.txt
k -n kube-system get cm kubeadm-config -o jsonpath='{.data.ClusterConfiguration}' | grep podSubnet
k get csidrivers --no-headers 2>/dev/null | wc -l > ~/cka-answers/c06-csidrivers.txt
# on the node:
ls /etc/cni/net.d/ | sort | head -1 > /root/cka-answers/c06-cni.txt
grep -m1 '"type"' /etc/cni/net.d/$(cat /root/cka-answers/c06-cni.txt)
```
