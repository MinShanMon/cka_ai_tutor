# Solution 05-09

```bash
k -n t09 get pod -o wide                                    # note the NODE
k -n t09 logs crasher --previous > ~/cka-answers/t09-previous.log      # contains "FATAL: license key CKA-7731 expired"
k -n t09 logs multi -c sidecar | grep ERROR > ~/cka-answers/t09-errors.log
```

On the node:
```bash
ssh <node>
sudo -i
crictl pods --name multi                                    # POD ID
crictl ps --pod <POD-ID>                                    # containers app + sidecar
crictl ps --name app --pod "$(crictl pods --name multi -q)" -q > /root/cka-answers/t09-container-id.txt
journalctl -u kubelet --since "30 min ago" --no-pager | grep -i 'back-off' | grep crasher | tail -1 > /root/cka-answers/t09-kubelet.log
exit; exit
```

Where logs live:

| Source | Where | How to read it |
|---|---|---|
| Container stdout/stderr | `/var/log/pods/<ns>_<pod>_<uid>/<container>/N.log`, written by the runtime | `kubectl logs`, `crictl logs` |
| Kubelet, containerd | journald | `journalctl -u kubelet`, `journalctl -u containerd` |
| Static control-plane pods | `/var/log/pods/kube-system_*` | Readable even when the API server is down |
