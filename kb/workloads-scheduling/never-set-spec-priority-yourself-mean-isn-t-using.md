---
question: "What does 'never set spec.priority yourself' mean? Isn't using a PriorityClass setting the priority myself?"
domain: workloads-scheduling
tags: priorityclass, priorityClassName, spec.priority, priority, admission, pc
k8s: "1.37"
source: model + checked with --dry-run=server on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 1
---

# What does 'never set spec.priority yourself' mean? Isn't using a PriorityClass setting the priority myself?

## Answer
Yes, **you** choose the priority, but you choose it **by name**, not by number. A pod spec has two priority fields:

| Field | Type | Who writes it |
|---|---|---|
| `spec.priorityClassName` | `<string>` | **you**: the class name, e.g. `high-priority` |
| `spec.priority` | `<integer>` | the **Priority admission controller** copies the class's `value` into it when the pod is created |

"Never set `spec.priority` yourself" means don't type the number into the pod YAML. Write the name and let admission fill in the number.

```
you write:            priorityClassName: high-priority
API server admission: looks up PriorityClass high-priority → value 1000000
stored pod:           priorityClassName: high-priority
                      priority: 1000000          ← added for you
```

The number lives in one place, the PriorityClass. If a pod sets its own number, admission rejects it, unless it happens to equal the computed value.

## How to find it in the exam
1. `k explain pod.spec | grep -A1 -E '^  priority(ClassName)?\b'` shows `priority <integer>` ("The priority value. Various system components use this field…") and `priorityClassName <string>`.
2. `k explain pod.spec.priority` says it is populated from the class name by the admission controller.
3. Docs: kubernetes.io → Concepts → Scheduling, Preemption and Eviction → Pod Priority and Preemption.

## Example
```yaml
spec:
  priorityClassName: high-priority   # you write this
  # priority: 1000000                # don't: admission fills it
  containers:
  - name: c
    image: busybox:1.37
```
Checked with `--dry-run=server`:
- Class name only: stored with `priority: 2000000000` (`system-cluster-critical`).
- `priority: 5` + class `system-cluster-critical`: `Forbidden: the integer value of priority (5) must not be provided in pod spec; priority admission controller computed 2000000000 from the given PriorityClass name`.
- `priority: 1000000` with no class: `Forbidden … computed 0 from the given PriorityClass name`.

## Check
```bash
k -n <ns> get pods -o custom-columns=NAME:.metadata.name,CLASS:.spec.priorityClassName,PRIO:.spec.priority
```
CLASS is your name, and PRIO is the number filled in for you.

## Exam traps
- Writing only `priority: 1000000` looks right but is rejected. Use `priorityClassName`.
- The class must exist first, or you get `no PriorityClass with name … was found`.
- `-o yaml` on a running pod shows both fields. Don't copy `priority:` into a new manifest.

## Related
- Lab 02-05 Taints, tolerations, PriorityClass (Q3, Q4)
- kb/workloads-scheduling/priority-pod-get-no-priorityclass-global-default-priority-0.md

## Also asked as
- What does 'never set spec.priority yourself' mean? Isn't using a PriorityClass setting the priority myself? (2026-11-28)
- What do u means Never set priority yourself? creating priorityclass and using in pod is setting priority by myself? (2026-11-28)
