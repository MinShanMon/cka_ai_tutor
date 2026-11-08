# Local CKA lab (Apple Silicon Mac)

This builds a real kubeadm cluster on Ubuntu 24.04 arm64 VMs with Multipass: 1 control plane and 2 workers, running Kubernetes **v1.37**, the exam version.

| Node | CPU | RAM | Disk | Role |
|---|---|---|---|---|
| `cka-cp` | 2 | 4 GB | 20 GB (thin) | control plane, etcd (stacked) |
| `cka-w1` | 2 | 2 GB | 20 GB (thin) | worker |
| `cka-w2` | 2 | 2 GB | 20 GB (thin) | worker |

> **16 GB Mac:** the workers get 2 GB each. That's enough for every lab (metrics-server, Traefik, cert-manager), but close heavy apps while the lab runs. With 32 GB, set `W_MEM="3G"` in `config.env`.

**What's installed:**

| Component | Version |
|---|---|
| containerd | 2.x (Docker apt repo), `SystemdCgroup = true` |
| kubeadm, kubelet, kubectl | from pkgs.k8s.io, pinned and **held** |
| Calico (CNI, NetworkPolicy) | v3.33, pod CIDR `10.244.0.0/16` |
| metrics-server | v0.9.1 |
| local-path-provisioner | v0.0.37 (default StorageClass) |
| etcdctl / etcdutl / crictl | arm64, on every node |

**Why Calico:** its manifest install has solid multi-arch (arm64) support, it enforces NetworkPolicy, and it's light enough for 2 GB workers. Cilium needs roughly 300–500 MB per agent.

## Prerequisites

- An Apple Silicon Mac. Tested here on an M1 Pro with 16 GB RAM, macOS 26.6.
- **Multipass** (`brew install --cask multipass`) on its default `qemu` driver. Snapshots need that driver: check with `multipass get local.driver`.
- `kubectl` on the Mac (`brew install kubectl`). Any v1.36–v1.38 client works.
- About **25 GB of free disk**: the 3 VMs plus the clean snapshot.

## Create

```bash
cd local-lab
./up.sh                       # ~10–15 min: VMs, node prep (cloud-init), kubeadm init/join, Calico, add-ons
./doctor.sh                   # every line should be OK
./snapshot.sh                 # save the "clean" state (stops the VMs ~1 min, then starts them)
export KUBECONFIG=~/.kube/cka-lab
```

**Upgrade practice:** set `K8S_VERSION="1.36"` in `config.env`, then `./down.sh && ./up.sh && ./snapshot.sh`. Lab 01-11 then upgrades 1.36 → 1.37 for real.

## Daily use

```bash
export KUBECONFIG=~/.kube/cka-lab          # or: ./kubeconfig.sh to refresh it
cd .. && ./bootstrap.sh && run-session.sh 01

# exam-style: work from inside the control plane
multipass shell cka-cp
k get nodes                                # alias, completion, $do, $now preset
ssh cka-w1                                 # passwordless, like the exam's "ssh <node>"
cd ~/cka-tutor                             # the repo is mounted here from your Mac
```

Labs that need a node shell use `scripts/node-exec.sh <node> '<cmd>'`. On the Mac it calls `multipass exec`. Inside a VM it uses `ssh`.

## Snapshot and restore

```bash
./snapshot.sh        # replace the clean snapshot (only from a healthy cluster; --force to override)
./restore.sh         # all VMs back to clean (~2–4 min); also refreshes /etc/hosts and the kubeconfig
reset-lab.sh 05 12 --snapshot     # the same thing, from a lab
```

Multipass can only snapshot **stopped** VMs. `snapshot.sh` stops them, takes the snapshots, and starts them again. Restoring discards everything done since the snapshot (`--destructive`).

## Destroy

```bash
./down.sh            # asks first; deletes VMs + snapshots + ~/.kube/cka-lab
```

## Troubleshooting common Mac issues

| Symptom | Cause | Fix |
|---|---|---|
| `kubectl` times out and `multipass list` shows no IPs | A **VPN** (Tailscale, corporate) took over routing or DNS for 192.168.x | Disconnect the VPN or exclude 192.168.64.0/18 and 192.168.252.0/24 from it, then `multipass restart --all` |
| After **sleep/wake**, nodes are NotReady for a minute or pods show odd timestamps | VM clocks drift during sleep | Wait 1–2 min. If it persists: `multipass restart --all`, then `./doctor.sh` |
| `multipass launch` hangs at "Waiting for initialization" | Image download, or cloud-init still running | `multipass exec <vm> -- cloud-init status --long`; logs in `local-lab/.state/launch-*.log` |
| `restore.sh` works but kubectl fails | The CP's IP changed | `./kubeconfig.sh` (restore runs it for you) |
| **Disk** almost full | Snapshots grow as VMs change | `./doctor.sh` shows free space. `./down.sh && ./up.sh && ./snapshot.sh` rebuilds small; `brew cleanup` helps too |
| `multipass` reports "ssh connection failed" | The VM is wedged | `multipass restart <vm>`; if that fails, `./restore.sh` |
| Pods Pending with "Insufficient memory" | 2 GB workers are full | `kubectl delete ns -l cka-tutor=lab` removes old lab namespaces |

## Lima fallback

Multipass works on this Mac, so `up.sh` creates VMs with Multipass only. If a future macOS breaks Multipass, the fallback is Lima with the `vz` driver:
1. `brew install lima`
2. Create VMs named `cka-cp`, `cka-w1` and `cka-w2` from `template://ubuntu-24.04` with `--vm-type=vz`.
3. Run the `runcmd` steps from `cloud-init/node.yaml.tmpl` as a provision script.
4. Set `VM_TOOL="lima"`. `node-exec.sh`, `doctor.sh` and `kubeconfig.sh` support Lima; `up.sh` doesn't yet.
