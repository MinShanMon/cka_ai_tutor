# Lab 01-09 · etcd backup and restore (25 min) · DESTRUCTIVE

**Goal:** take an etcd snapshot, then roll the cluster back to it.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#backing-up-an-etcd-cluster · https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#restoring-an-etcd-cluster

## Task (control-plane node, as root)
1. Save an etcd snapshot to `/root/cka-backup/etcd.db`. Use the certificates in `/etc/kubernetes/pki/etcd/`.
2. **After** the snapshot, create ConfigMap `after-backup` in namespace `c09` (from your kubectl machine).
3. Restore the snapshot into the new data directory `/var/lib/etcd-restore`, and make the etcd static pod use it.
4. When the cluster is back: ConfigMap `c09/keep-me` exists, and `c09/after-backup` is **gone**. That proves the restore worked.

Stuck, or the cluster is down? Run `reset-lab.sh 01 09`. It puts back the original etcd data directory.
