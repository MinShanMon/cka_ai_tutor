---
question: "Why does kubectl on a worker node say 'connection to the server localhost:8080 was refused', even with --dry-run=client?"
domain: troubleshooting
tags: localhost:8080, connection refused, kubeconfig, worker node, ssh node, dry-run client, static pod
k8s: "1.37"
source: model + checked on cka-w1 (no ~/.kube, v1.37.2)
refs: https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 2
---

# Why does kubectl on a worker node say 'connection to the server localhost:8080 was refused', even with --dry-run=client?

## Answer
kubectl on that machine has **no kubeconfig**, so it doesn't know where the API server is. With no `~/.kube/config` and no `$KUBECONFIG`, kubectl falls back to `http://localhost:8080`, where nothing listens. Worker nodes normally have no admin kubeconfig: only the kubelet's own `/etc/kubernetes/kubelet.conf`, which isn't for you.

`--dry-run=client` doesn't help: kubectl still asks the API server for its list of resource types (discovery) before it builds the YAML.

```
cka-cp (or exam host)  : ~/.kube/config  → k works  → generate YAML here
cka-w1 (worker)        : no kubeconfig   → k fails  → only files / systemctl / crictl here
```

## How to find it in the exam
1. Read the error: `localhost:8080` = "no kubeconfig found". (A wrong IP/port or "x509" error = a kubeconfig exists but is broken.)
2. `ls ~/.kube; echo $KUBECONFIG` shows there's nothing to use.
3. Fix: run `k` on the machine you started on (the jump host / control plane), then bring the YAML to the node: copy-paste with `cat`, or `scp file.yaml <node>:`.
4. On the node, check things with node tools: `sudo crictl ps`, `systemctl status kubelet`, `journalctl -u kubelet`.

## Example
```bash
# on cka-cp (k works)
k run static-web --image=nginx:1.30-alpine --labels=cka-tutor=w06 --port=80 $do > static-web.yaml
scp static-web.yaml cka-w1:          # or: cat static-web.yaml, then paste on the node
ssh cka-w1
sudo cp static-web.yaml /etc/kubernetes/manifests/
```

## Check
```bash
sudo crictl ps | grep static-web     # on the node: the container is running
```

## Exam traps
- Don't "fix" it by pointing kubectl at `/etc/kubernetes/kubelet.conf`: that's the kubelet's identity, with limited rights.
- Don't copy admin.conf to the worker. You don't need it, and the exam doesn't expect it.
- Writing a static pod by hand on the node also works (no kubectl needed): it's a plain Pod YAML.

## Related
- Lab 02-06 Static pods, Q2
- kb/workloads-scheduling/that-node-mean-static-pod-task-find-kubelet-s-staticpodpath.md

## Also asked as
- Why does kubectl on a worker node say 'connection to the server localhost:8080 was refused', even with --dry-run=client? (2026-12-01)
- ubuntu@cka-w1:~$ k run static-web ... > static-web.yaml → The connection to the server localhost:8080 was refused (2026-12-01)
