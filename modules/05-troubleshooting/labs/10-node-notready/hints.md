## Hint 1
`kubectl describe node <node>`: the Conditions say "Kubelet stopped posting node status". The kubelet is the agent that reports node status, so go to the node:
```bash
ssh <node>
sudo -i
systemctl status kubelet
```

## Hint 2
The kubelet is inactive **and disabled**. Start it, then read its logs straight away. It may still fail:
```bash
journalctl -u kubelet -e --no-pager | tail -20
```
"connection refused ... containerd.sock" means the container runtime is down too. `systemctl status containerd`.

## Hint 3
```bash
systemctl enable --now containerd
systemctl enable --now kubelet
systemctl is-enabled kubelet containerd     # enabled enabled
```
Back on your kubectl machine: `kubectl get nodes -w`.
