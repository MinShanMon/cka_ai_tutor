# Solution 05-11

```bash
ssh <worker>; sudo -i
journalctl -u kubelet -e --no-pager | tail
```

The kubelet reports one error at a time, in either order:

**Error A:** `unable to load client CA file /etc/kubernetes/pki/ca-cert.pem`
```bash
vim /var/lib/kubelet/config.yaml            # clientCAFile: /etc/kubernetes/pki/ca.crt
```

**Error B:** `unable to load bootstrap kubeconfig: stat /etc/kubernetes/bootstrap-kubelet.conf: no such file`
```bash
systemctl cat kubelet | grep -n kubeconfig  # --kubeconfig=/etc/kubernetes/kubelet-conf.yaml (doesn't exist)
vim /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf     # path shown by systemctl cat
#   --kubeconfig=/etc/kubernetes/kubelet.conf
```

Then:
```bash
systemctl daemon-reload
systemctl restart kubelet
systemctl status kubelet
exit; exit
k get nodes -w
```

Lessons:
- `daemon-reload` is needed after any change to a unit or drop-in. It isn't needed for `config.yaml`.
- Read the **path** in the error message and check that it exists (`ls`).
