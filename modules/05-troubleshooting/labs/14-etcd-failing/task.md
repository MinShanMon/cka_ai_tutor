# Lab 05-14 · Troubleshoot: failing etcd (20 min) · DESTRUCTIVE

**Goal:** recognise "etcd is down" from the API server's symptoms, fix the etcd static pod, and check it with `etcdctl`.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/ · https://etcd.io/docs/v3.6/op-guide/configuration/

## Task
The cluster stopped responding after "certificate maintenance" on the control-plane node.

1. Get etcd and the API server healthy again. There's more than one fault, all in `/etc/kubernetes/manifests/etcd.yaml`.
2. Don't restore an etcd snapshot, and don't touch `/var/lib/etcd`.
3. As root on the control-plane node, confirm with:
   ```bash
   ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
     --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt \
     --key=/etc/kubernetes/pki/etcd/server.key endpoint health
   ```

Stuck? Run `reset-lab.sh 05 14`.
