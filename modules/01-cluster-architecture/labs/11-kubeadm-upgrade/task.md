# Lab 01-11 · kubeadm cluster upgrade (30 min) · DESTRUCTIVE

**Goal:** do an exam-style upgrade, control plane then one worker, with drain/uncordon.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/ · https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/

## Task
Read the target version: `sed -n 1p ~/.cka-tutor/session/c11`. Setup printed it too. If it says `none`, there's nothing newer to upgrade to. Just run `kubeadm upgrade plan` on the control plane and read its output.

1. Upgrade the **control-plane** node to the target version: kubeadm, the control-plane components, kubelet and kubectl.
2. Upgrade the **first worker** (line 4 of that file) to the same version.
3. Drain each node before upgrading its kubelet, and uncordon it afterwards.
4. Keep the `kubeadm`, `kubelet` and `kubectl` packages **held** on both nodes when you're done.

The other workers may stay on the old version. Version skew allows it.
Locally, take a snapshot first. The only way back is `local-lab/restore.sh`.
