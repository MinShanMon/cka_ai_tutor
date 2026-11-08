## Hint 1
Get the endpoint and cert paths from the etcd manifest instead of memorising them:
```bash
grep -E 'listen-client|cert-file|key-file|trusted-ca' /etc/kubernetes/manifests/etcd.yaml
```
`etcdctl ... snapshot save <file>` needs `--endpoints`, `--cacert`, `--cert` and `--key`.

## Hint 2
- From etcd 3.6 on, restore with **`etcdutl`** (`etcdutl snapshot restore <file> --data-dir <new-dir>`). It works offline and needs no certificates.
- Then change the `etcd-data` **hostPath** in `/etc/kubernetes/manifests/etcd.yaml` to the new directory. The kubelet restarts etcd on its own.

## Hint 3
```bash
E="--endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
ETCDCTL_API=3 etcdctl $E snapshot save /root/cka-backup/etcd.db
etcdutl snapshot status /root/cka-backup/etcd.db -w table
# (create cm after-backup now, from kubectl)
etcdutl snapshot restore /root/cka-backup/etcd.db --data-dir /var/lib/etcd-restore
vim /etc/kubernetes/manifests/etcd.yaml        # volumes: etcd-data: hostPath: path: /var/lib/etcd-restore
watch crictl ps                                 # etcd restarts, then kube-apiserver recovers (1–2 min)
```
If the API server keeps returning odd errors afterwards, restart the kubelet: `systemctl restart kubelet`.
