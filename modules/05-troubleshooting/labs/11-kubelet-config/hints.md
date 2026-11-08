## Hint 1
```bash
ssh <node>; sudo -i
systemctl status kubelet             # activating (auto-restart)? exit code?
journalctl -u kubelet -e --no-pager | grep -iE 'error|failed' | tail
```
Fix one error, run `systemctl restart kubelet`, and read the logs again. Errors show up one at a time.

## Hint 2
The kubelet is configured in two places:
- `systemctl cat kubelet` shows the unit plus the kubeadm drop-in `10-kubeadm.conf`, which sets `--kubeconfig` and `--bootstrap-kubeconfig`.
- `/var/lib/kubelet/config.yaml` is the KubeletConfiguration (`clientCAFile`, `staticPodPath`, `cgroupDriver`, ...).

Every path in them must exist. Check with `ls -l /etc/kubernetes/ /etc/kubernetes/pki/`.

## Hint 3
- `clientCAFile` should be `/etc/kubernetes/pki/ca.crt`.
- In the drop-in, `--kubeconfig` should be `/etc/kubernetes/kubelet.conf`. When that file is missing, the kubelet falls back to the bootstrap kubeconfig, which no longer exists, so the error message names the *bootstrap* file.
- After editing a drop-in: `systemctl daemon-reload && systemctl restart kubelet`.
