# Solution 01-06

```bash
CP=$(k get nodes -l node-role.kubernetes.io/control-plane -o name | cut -d/ -f2)
k get node $CP -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}' > ~/cka-answers/c06-runtime.txt
k -n kube-system get cm kubeadm-config -o jsonpath='{.data.ClusterConfiguration}' | awk '/podSubnet/{print $2}' > ~/cka-answers/c06-pod-cidr.txt
k get csidrivers --no-headers 2>/dev/null | wc -l | tr -d ' ' > ~/cka-answers/c06-csidrivers.txt

ssh $CP; sudo -i
grep containerRuntimeEndpoint /var/lib/kubelet/config.yaml     # or kubeadm-flags.env
echo unix:///run/containerd/containerd.sock > /root/cka-answers/c06-cri-socket.txt
ls /etc/cni/net.d/                                             # e.g. 10-calico.conflist
ls /etc/cni/net.d/ | sort | head -1 > /root/cka-answers/c06-cni.txt
grep -m1 '"type"' /etc/cni/net.d/10-calico.conflist            # "type": "calico"
echo calico > /root/cka-answers/c06-cni-plugin.txt
```

The three interfaces:

| Interface | Who calls whom | Where to look on a node |
|---|---|---|
| **CRI** | kubelet → container runtime, over a gRPC socket | `containerRuntimeEndpoint`; `crictl` speaks CRI |
| **CNI** | runtime → CNI binaries, which set up the pod network | `/etc/cni/net.d` (config), `/opt/cni/bin` (plugins) |
| **CSI** | kubelet + external sidecars → storage driver | `CSIDriver` and `CSINode` objects; drivers usually run as a DaemonSet + controller Deployment |

`local-path` is **not** a CSI driver; it uses hostPath under the hood. That's why the CSIDriver count can be 0.
