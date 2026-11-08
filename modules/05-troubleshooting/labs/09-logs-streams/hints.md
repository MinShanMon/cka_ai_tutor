## Hint 1
- `kubectl logs` takes `-c <container>` for multi-container pods and `-p` / `--previous` for the last crashed instance.
- On the node, `crictl ps` lists the running containers. `crictl pods` lists the pod sandboxes.

## Hint 2
- `crictl ps --name app --pod <pod-id>` narrows the list. `crictl pods --name multi -q` prints the pod sandbox ID.
- The kubelet runs as a systemd service, so use `journalctl -u kubelet`. Use `--since "15 min ago"` and grep for the container name.

## Hint 3
```bash
k -n t09 logs crasher --previous > ~/cka-answers/t09-previous.log
k -n t09 logs multi -c sidecar | grep ERROR > ~/cka-answers/t09-errors.log
ssh <node>; sudo -i
crictl ps --name app --pod "$(crictl pods --name multi -q)" -q > /root/cka-answers/t09-container-id.txt
journalctl -u kubelet --since "30 min ago" --no-pager | grep -i 'back-off' | grep crasher | tail -1 > /root/cka-answers/t09-kubelet.log
```
