---
question: "If another label also lands the pod on the right node (e.g. zone=east), can I use it instead of the label the task names?"
domain: exam-tips
tags: nodeselector, kubernetes.io/hostname, zone, label, task wording, grader, follow the task, same result
k8s: "1.37"
source: repo (modules/02-workloads-scheduling/labs/05-taints-priority/verify.sh) + model
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#nodeselector, https://kubernetes.io/docs/reference/labels-annotations-taints/#kubernetesiohostname
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 1
---

# If another label also lands the pod on the right node (e.g. zone=east), can I use it instead of the label the task names?

## Answer
**No. Follow the task.** If the task names a field and a key ("a nodeSelector on `kubernetes.io/hostname`"), the grader checks **that field in the spec**, not only where the pod ended up.

In lab 02-05, `nodeSelector: {zone: east}` would put `gpu-job` on `cka-w1` today, because only `cka-w1` has `zone=east`, left over from lab 02-04. But verify.sh reads `.spec.nodeSelector.kubernetes\.io/hostname` and expects `cka-w1`. With `zone: east` it gets an empty string, so the check fails.

Why the task's label is also the better choice:

| | `zone: east` | `kubernetes.io/hostname: cka-w1` |
|---|---|---|
| Who sets it | you, in an earlier lab (it can be removed, or added to more nodes) | the kubelet, automatically, on every node |
| Means | "any node in zone east" (a group) | "exactly this node" |
| Matches the task | no | yes |

`kubernetes.io/hostname` is a well-known label that every node has. It's the standard way to pin to one node with a nodeSelector or affinity.

Adding **both** keys is valid, because nodeSelector ANDs all its entries. But extra conditions that the task didn't ask for are a risk: if the extra label disappears, the pod becomes unschedulable. Add only what the task names.

General exam rule: when the task names a field, key, name, image or path, use exactly that. When it only states an outcome ("must run only on nodes with zone=east"), any correct method works unless it says which one ("Use a nodeSelector").

## How to find it in the exam
1. Read the task line for the **field + key** it names. That's what gets graded.
2. See which labels a node has: `k get node cka-w1 --show-labels`, or as columns: `k get nodes -L kubernetes.io/hostname,zone`.
3. Docs: kubernetes.io → Reference → Well-Known Labels, Annotations and Taints → `kubernetes.io/hostname`.

## Example
```yaml
spec:
  nodeSelector:
    kubernetes.io/hostname: cka-w1   # what the task names
```

## Check
```bash
k -n w05 get pod gpu-job -o jsonpath='{.spec.nodeSelector}{"\n"}'
```
should print `{"kubernetes.io/hostname":"cka-w1"}`.

## Exam traps
- "It ends up on the right node" isn't the same as "the task is done". Graders check the spec.
- Labels from earlier tasks or labs stay on nodes. Don't rely on them in later tasks.
- In jsonpath, escape the dots in the key: `{.spec.nodeSelector.kubernetes\.io/hostname}`.

## Related
- Lab 02-05 Q2 (`gpu-job`), lab 02-04 Q1–Q2 (`zone=east`)
- kb/exam-tips/lab-task-says-worker-without-naming-node-chosen.md

## Also asked as
- If another label also lands the pod on the right node (e.g. zone=east), can I use it instead of the label the task names? (2026-11-28)
- can i use like nodeSelector zone: east since zone:east is only specified for w1? or need to follow the question? (2026-11-28)
