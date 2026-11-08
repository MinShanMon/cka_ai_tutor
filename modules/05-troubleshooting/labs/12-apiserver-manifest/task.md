# Lab 05-12 · Troubleshoot: broken kube-apiserver manifest (20 min) · DESTRUCTIVE

**Goal:** debug the control plane when `kubectl` is dead, using only node tools.
**Docs:** https://kubernetes.io/docs/reference/command-line-tools-reference/kube-apiserver/ · https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/ · https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/

## Task
Someone edited the kube-apiserver static pod manifest on the control-plane node. `kubectl` now fails.

1. Get the API server healthy again (`kubectl get nodes` works). There's **more than one** fault.
2. Fix the manifest in place. Don't run `kubeadm init` or `kubeadm reset`.
3. Leave no extra files in `/etc/kubernetes/manifests/`.

Note the node name now, while kubectl still works (`kubectl get nodes`).
Stuck? Run `reset-lab.sh 05 12`.
