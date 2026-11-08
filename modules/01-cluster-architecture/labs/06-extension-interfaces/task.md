# Lab 01-06 · Extension interfaces: CNI, CSI, CRI (12 min)

**Goal:** find out how a node is wired to its runtime, network and storage plugins. These are short questions; the exam asks this kind.
**Docs:** https://kubernetes.io/docs/concepts/architecture/cri/ · https://kubernetes.io/docs/concepts/extend-kubernetes/compute-storage-net/network-plugins/ · https://kubernetes.io/docs/concepts/storage/volumes/#csi

## Task
On your kubectl machine, write to `~/cka-answers/`:
1. `c06-runtime.txt`: the container runtime **and version** of the control-plane node, exactly as `kubectl get nodes -o wide` shows it (e.g. `containerd://1.7.0`).
2. `c06-pod-cidr.txt`: the cluster's Pod network CIDR (`podSubnet`) from the kubeadm ClusterConfiguration.
3. `c06-csidrivers.txt`: the number of CSIDriver objects in the cluster.

On the **control-plane node**, as root, write to `/root/cka-answers/`:

4. `c06-cri-socket.txt`: the CRI endpoint the kubelet uses (e.g. `unix:///run/xyz.sock`).
5. `c06-cni.txt`: the file name of the CNI config the runtime uses. That's the first file, in lexical order, in the CNI config directory.
6. `c06-cni-plugin.txt`: the `type` of the first plugin in that CNI config (e.g. `bridge`).
