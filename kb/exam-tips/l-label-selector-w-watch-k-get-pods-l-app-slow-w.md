---
question: "What do -l (label selector) and -w (watch) do in k get pods -l app=slow -w?"
domain: exam-tips
tags: kubectl get, label selector, -l, --selector, -w, --watch, labels, --show-labels, pod-template-hash
k8s: "1.37"
source: model + kubectl get --help on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/, https://kubernetes.io/docs/reference/kubectl/generated/kubectl_get/
created: 2026-11-27
updated: 2026-11-27
last_asked: 2026-11-27
times_asked: 1
---

# What do -l (label selector) and -w (watch) do in k get pods -l app=slow -w?

## Answer
| Part | Meaning |
|---|---|
| `k -n w03 get pods` | list the pods in namespace w03 |
| `-l app=slow` | **label selector**: only the pods whose label `app` equals `slow`. You don't need the pod name |
| `-w` | **watch**: don't exit. Print a new line each time a matching pod changes (status, READY, RESTARTS). Ctrl-C to stop |

Why use a label rather than a name: Deployment pods get random names (`slow-54775645b9-mrxs9`), and the name **changes** every time a pod is replaced (rollout, crash-replace, delete). The label `app=slow` comes from the Deployment's pod template, so every pod of that Deployment has it, old and new. `k get pod <name>` only ever shows one pod, and it stops working once that pod is gone.

Name vs label:
```
k get pod slow-54775645b9-mrxs9     # exactly this one pod; breaks after it's replaced
k get pods -l app=slow              # every pod of Deployment slow, whatever its name
k get pods -l app=slow -w           # same, and keep printing changes live
```

## How to find it in the exam
1. `k get --help | grep -A1 -- '-l, --selector='`: "Selector (label query) to filter on, supports '=', '==', '!=', 'in', 'notin'."
2. `k get --help | grep -A1 -- '-w, --watch='`: "After listing/getting the requested object, watch for changes."
3. See which labels exist: `k -n w03 get pods --show-labels` (LABELS column, e.g. `app=slow,pod-template-hash=…`), or `k -n w03 get deploy slow -o wide` (SELECTOR column).

## Example
```bash
k -n w03 get pods --show-labels              # find the label
k -n w03 get pods -l app=slow -w             # watch slow's pods (Ctrl-C to stop)
k -n w03 get pods -l 'app in (web,slow)'     # several values
k -n w03 get pods -l app!=web                # everything except web
k -n w03 delete pod -l app=web               # works on other verbs too
k -n w03 logs -l app=web                     # logs from all matching pods
```

## Check
`k -n w03 get pods -l app=slow` should list only `slow-…` pods. An empty result (`No resources found`) means the label key or value is wrong, so check `--show-labels`.

## Exam traps
- `-w` never returns. Press Ctrl-C before your next command, or run it in a second terminal.
- With `-w`, only new **events** print. A pod that doesn't change prints once.
- Labels are case-sensitive, and `app=Slow` ≠ `app=slow`.
- `-l` filters by **labels**, not by name. `-l slow` means "has a label key `slow`", which is a different thing.
- Use quotes for `in (...)` / `!=` so the shell doesn't interpret `(` or `!`.

## Related
- Lab 02-03 Probes and self-healing (watch `slow` stop restarting, watch `web` pods be replaced)
- kb/workloads-scheduling/difference-between-readinessprobe-livenessprobe.md

## Also asked as
- explain this cli. what is know is k get pods, and then get the pod names and use with k get pod <podname>. k -n w03 get pods -l app=slow -w (2026-11-27)
