# Lab 05-11 · Troubleshoot: broken kubelet configuration (18 min) · DESTRUCTIVE

**Goal:** read kubelet errors in journald and fix them in the right place: the config file or the systemd drop-in.
**Docs:** https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/ · https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/kubelet-integration/

## Task
After a "config cleanup", a worker node went `NotReady` and its kubelet won't stay up.

1. Find and fix **every** kubelet misconfiguration on that node. There's more than one.
2. Don't reinstall packages, and don't run `kubeadm join` or `kubeadm reset`.
3. The node must be `Ready`, with `kubelet` active.

Stuck? Run `reset-lab.sh 05 11`.
