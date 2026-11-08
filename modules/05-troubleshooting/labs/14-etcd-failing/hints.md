## Hint 1
kubectl fails, so go to the control plane:
```bash
ssh <cp>; sudo -i
crictl ps -a | grep -E 'etcd|apiserver'
crictl logs $(crictl ps -a --name etcd -q | head -1) 2>&1 | tail
```
The API server crash-looping is often a *symptom*. Check etcd first.

## Hint 2
- The etcd logs complain that a certificate file doesn't exist. Run `ls /etc/kubernetes/pki/etcd/`.
- Once etcd runs, the API server logs still show `connection refused` on `127.0.0.1:2379`. Compare `--listen-client-urls` in etcd.yaml with `--etcd-servers` in kube-apiserver.yaml.

## Hint 3
In `/etc/kubernetes/manifests/etcd.yaml`:
- `--cert-file=/etc/kubernetes/pki/etcd/server.crt`
- `--listen-client-urls=https://127.0.0.1:2379,https://<node-ip>:2379`

Wait 1–2 minutes for etcd, then the API server, to come back.
