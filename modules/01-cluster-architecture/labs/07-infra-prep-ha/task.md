# Lab 01-07 · Node prerequisites and HA control plane (12 min)

**Goal:** know (and persist) what a node needs before `kubeadm init/join`, and read the HA-relevant facts of a cluster.
**Docs:** https://kubernetes.io/docs/setup/production-environment/container-runtimes/#install-and-configure-prerequisites · https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/ha-topology/

## Part 1: prerequisites (on the worker shown by `cat ~/.cka-tutor/session/c07-node`)
Someone removed the persistent kernel configuration from this node. It still works, but would break after a reboot.

1. Create `/etc/modules-load.d/k8s.conf` so that `overlay` and `br_netfilter` load at boot. Load them now too.
2. Create `/etc/sysctl.d/k8s.conf` setting `net.bridge.bridge-nf-call-iptables = 1`, `net.bridge.bridge-nf-call-ip6tables = 1` and `net.ipv4.ip_forward = 1`, and apply it.
3. Make sure swap is off **and** has no active entry in `/etc/fstab`.

## Part 2: HA facts (write to `~/cka-answers/` on your kubectl machine)
4. `c07-etcd-members.txt`: the number of etcd members in this cluster. Use `etcdctl member list` on the control plane.
5. `c07-endpoint.txt`: the `controlPlaneEndpoint` from the kubeadm ClusterConfiguration, or `none` if it isn't set.
6. `c07-topology.txt`: `stacked` or `external`, depending on where this cluster's etcd runs.
