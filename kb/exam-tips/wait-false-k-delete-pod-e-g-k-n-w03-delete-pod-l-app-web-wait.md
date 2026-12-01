---
question: "What does --wait=false do in k delete pod, e.g. k -n w03 delete pod -l app=web --wait=false?"
domain: exam-tips
tags: kubectl delete, --wait, --wait=false, --grace-period, --now, --force, self-healing, Terminating, ReplicaSet
k8s: "1.37"
source: model + kubectl delete --help (v1.36 client)
refs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_delete/, https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-termination
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 2
---

# What does --wait=false do in k delete pod, e.g. k -n w03 delete pod -l app=web --wait=false?

## Answer
By default (`--wait=true`) `kubectl delete` **blocks**: it sends the delete, then sits there until the pod is fully gone (graceful shutdown, up to 30 s by default). `--wait=false` sends the delete and **returns at once**. The pod is still shutting down (`Terminating`) in the background. Nothing else changes: the pod is deleted either way, just as gently.

Why lab 02-03 Q4 uses it: you want to *see* self-healing. The ReplicaSet creates the replacement the moment the old pod is marked for deletion. If kubectl waits, by the time your prompt comes back the old pod is gone and the new one may already be Running, so you miss the overlap. With `--wait=false`, the next `get pods` shows both:

```
web-7d9f…-abcde   1/1   Terminating         0   5m    ← the one you deleted
web-7d9f…-xyz12   0/1   ContainerCreating   0   1s    ← replacement from the ReplicaSet
```

| Flag | Effect |
|---|---|
| (default) `--wait=true` | delete, then block until the object is gone |
| `--wait=false` | delete, return immediately; shutdown continues in background |
| `--now` | same as `--grace-period=1`: shut down almost at once |
| `--grace-period=0 --force` | skip graceful shutdown, remove from the API at once (risky) |

## How to find it in the exam
1. `k delete --help | grep -A1 -- '--wait='`: "If true, wait for resources to be gone before returning." The default shown is `--wait=true`, so you turn it off with `=false`.
2. Same help: `grep -A1 -- '--now='` and `grep -A1 -- '--grace-period='` for the "make it faster" flags.
3. Docs: kubernetes.io → Reference → kubectl → kubectl delete.

## Example
```bash
k -n w03 delete pod -l app=web --wait=false   # delete every pod labelled app=web, don't block
k -n w03 get pods                             # old pod Terminating, new pod ContainerCreating
k -n w03 get pods -l app=web -w               # or watch it live (Ctrl-C to stop)
```
Symbols: `-n w03` = namespace · `-l app=web` = label selector (pods whose label `app` is `web`) · `--wait=false` = a flag set to a value with `=` (the default is `true`) · `-w` = watch.

## Check
Right after the delete, `k -n w03 get pods` shows one `Terminating` and one new pod with a few seconds of AGE. A few seconds later only new pods remain, and the Deployment's READY count is back to its replicas.

## Exam traps
- `--wait=false` does **not** make the deletion faster or forced. It only gives your prompt back sooner. To shorten the shutdown itself use `--now` or `--grace-period=N`.
- In the exam, use it (or `--now`) to save time when you delete a pod and don't need to watch it disappear: a default delete can block for up to 30 s per pod.
- Don't add `--force --grace-period=0` out of habit: it removes the pod from the API before the container has actually stopped.
- `-l app=web` deletes **all** matching pods. To delete just one, use its name.

## Related
- Lab 02-03 Probes and self-healing, Q4
- kb/exam-tips/l-label-selector-w-watch-k-get-pods-l-app-slow-w.md
- kb/workloads-scheduling/pod-yaml-have-restartpolicy-value-need.md

## Also asked as
- explain this part. it a bit confuse me. what is the purpose of --wait=false? self-heal	k -n w03 delete pod -l app=web --wait=false then k -n w03 get pods (2026-12-01)
- So, normally I delete with k delete without --wait=true is the same as including wait true? (2026-12-01)
