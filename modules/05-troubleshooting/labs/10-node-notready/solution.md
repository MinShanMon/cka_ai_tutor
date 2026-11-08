# Solution 05-10

```bash
k get nodes                               # <worker> NotReady
k describe node <worker> | grep -A8 Conditions   # Unknown: Kubelet stopped posting node status
ssh <worker>
sudo -i
systemctl status kubelet                  # inactive (dead), disabled
systemctl start kubelet; journalctl -u kubelet -e | tail
#   ... "connect: connection refused" /run/containerd/containerd.sock
systemctl status containerd               # inactive, disabled
systemctl enable --now containerd
systemctl enable --now kubelet
systemctl is-enabled kubelet containerd
exit; exit
k get nodes -w ; k -n t10 get pod pinned
```

**Order matters:** the kubelet needs the CRI socket, so start containerd first.

**`enable` vs `start`:**
- `start` runs the service now only.
- `enable` makes it start at boot.
- `enable --now` does both.
