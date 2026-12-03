---
question: "Why does kubectl apply warn 'missing the kubectl.kubernetes.io/last-applied-configuration annotation', and is it a problem?"
domain: exam-tips
tags: apply,last-applied-configuration,annotation,save-config,create,warning
k8s: "1.37"
source: model, seen on the lab cluster (lab 02-08, kubectl v1.36 / server v1.37)
refs: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/
created: 2026-12-03
updated: 2026-12-03
last_asked: 2026-12-03
times_asked: 1
---

# Why does kubectl apply warn 'missing the kubectl.kubernetes.io/last-applied-configuration annotation', and is it a problem?

## Answer
**Harmless.** It means the object **already existed** and was made imperatively (`k create …`, `k run …`,
`k autoscale …` without `$do`). `k apply` keeps a copy of your file in the annotation
`kubectl.kubernetes.io/last-applied-configuration`, so that next time it can tell which fields *you*
removed from the file. Imperative commands don't write that annotation, so the first `apply` warns,
**adds it for you** ("will be patched automatically") and applies your file. The last line
(`configured`) says it worked.

| Output word | Meaning |
|---|---|
| `created` | didn't exist, now does |
| `configured` | existed, something changed |
| `unchanged` | existed, file = live object |

## How to find it in the exam
1. Read the last line of the output: `created` / `configured` / `unchanged` is the result; the Warning is advice.
2. `k get <kind> <name> -o yaml | grep -A1 last-applied`: after the apply, the annotation is there.
3. `k create --help | grep -A1 -- '--save-config'`: the flag that writes the annotation at create time.

## Example
```bash
k -n w08 autoscale deploy burner --min=1 --max=4 --cpu=50%   # creates the HPA, no annotation
k -n w08 apply -f burner-hpa.yaml                            # Warning … patched automatically / configured
k -n w08 apply -f burner-hpa.yaml                            # no warning now / unchanged
```

## Check
`k -n w08 get hpa burner`: the object has the values from your file.

## Exam traps
- Pick one route per object: either the imperative command **or** `$do > file` + `apply`. Doing both
  isn't wrong, just double work, and is how this warning appears.
- If the warning shows up when you expected `created`, the object already existed (maybe from an earlier
  try): check that the live object now matches the task.

## Related
- Lab 02-08 Q1 (session pack 03).
- kb/workloads-scheduling/hpa-get-created-first-then-used-deployment-one-points-at.md

## Also asked as
- (pasted the apply output) Warning: resource horizontalpodautoscalers/burner is missing the kubectl.kubernetes.io/last-applied-configuration annotation … configured (2026-12-03)
