# Solution 01-09

```bash
ssh <cp>; sudo -i
export ETCDCTL_API=3
E="--endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
etcdctl $E snapshot save /root/cka-backup/etcd.db
etcdutl snapshot status /root/cka-backup/etcd.db -w table
```
In a second terminal:
```bash
k -n c09 create cm after-backup --from-literal=x=y
```
Back on the control plane:
```bash
etcdutl snapshot restore /root/cka-backup/etcd.db --data-dir /var/lib/etcd-restore
vim /etc/kubernetes/manifests/etcd.yaml
#   - hostPath:
#       path: /var/lib/etcd-restore      <- was /var/lib/etcd
#       type: DirectoryOrCreate
#     name: etcd-data
watch crictl ps                      # etcd and kube-apiserver come back
exit; exit
k -n c09 get cm                      # keep-me only
```

How the pieces fit:
- `snapshot save` talks to a running member over TLS, so it needs the certificates.
- `etcdutl snapshot restore` writes a new data directory offline. It doesn't need the certificates.
- Changing only the hostPath is enough: inside the container the path is still `/var/lib/etcd`, so `--data-dir` doesn't change.
- On a multi-member cluster you'd restore every member with matching `--name`, `--initial-cluster` and `--initial-advertise-peer-urls`.
