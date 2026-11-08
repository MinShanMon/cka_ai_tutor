## Hint 1
```bash
ssh <controlplane>; sudo -i
crictl ps -a | grep kube-apiserver          # Exited? count of attempts?
crictl logs <container-id> 2>&1 | tail
ls /var/log/pods/ | grep apiserver           # the same logs as files
```
If no apiserver container exists at all, check `journalctl -u kubelet | grep -i apiserver`. That's how YAML errors show up.

## Hint 2
The first error is `unknown flag: --authorization-modes`. After you fix it, a new container starts, then dies after a while with errors about connecting to etcd. Which port does etcd listen on? Run `grep listen-client /etc/kubernetes/manifests/etcd.yaml`.

## Hint 3
In `/etc/kubernetes/manifests/kube-apiserver.yaml`:
- `--authorization-mode=Node,RBAC`
- `--etcd-servers=https://127.0.0.1:2379`

**Edit in place.** If you back up first, put the copy in `/root`, not in the manifests directory. Then wait about 60 seconds and run `crictl ps | grep apiserver`.
