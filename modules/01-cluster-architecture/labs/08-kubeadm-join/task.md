# Lab 01-08 · kubeadm tokens and joining a node (20 min) · DESTRUCTIVE

**Goal:** join a node with a token and CA hash you produced yourself.
**Docs:** https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-join/ · https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-token/

## Task
A worker was reset with `kubeadm reset` and removed from the cluster. Its name is in `~/.cka-tutor/session/c08-node`; setup printed it too.

1. On the control plane, create a bootstrap token with TTL **2h** and description `cka-lab`.
2. Compute the `--discovery-token-ca-cert-hash` value for this cluster yourself, without `--print-join-command`. Write it (`sha256:<hex>`) to `~/cka-answers/c08-ca-hash.txt`.
3. Join the node to the cluster with that token and hash.
4. When it's `Ready`, label it `cka/rejoined=true`.

Stuck? Run `reset-lab.sh 01 08`.
