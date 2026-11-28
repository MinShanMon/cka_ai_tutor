---
question: "What priority does a pod get when no PriorityClass is the global default? Is priority 0 the default priority?"
domain: workloads-scheduling
tags: priorityclass, globalDefault, global default, default priority, priority 0, pc
k8s: "1.37"
source: model + checked with --dry-run=server on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 1
---

# What priority does a pod get when no PriorityClass is the global default? Is priority 0 the default priority?

## Answer
Two different "defaults", easy to mix up:

| Term | What it is | Exists out of the box? |
|---|---|---|
| **global default PriorityClass** | a PriorityClass **object** with `globalDefault: true` | **No.** A fresh cluster has only `system-cluster-critical` and `system-node-critical`, both `globalDefault: false`. You create one if you want it. |
| **priority 0** | the built-in **fallback number** | Yes, always |

When a pod has **no `priorityClassName`**, admission decides:
```
pod without priorityClassName
   │
   ├─ is there a PriorityClass with globalDefault: true?
   │     yes → pod gets that class's name + value
   │     no  → pod gets priority 0, priorityClassName stays empty
```
So yes: when there's no global-default class, **0 is the effective default priority**. It's a number, though, not a class. No PriorityClass called "default" or with value 0 exists.

More facts:
- Only **one** class can have `globalDefault: true`.
- Creating a global default later doesn't change existing pods. Only new pods get it.
- A class can have a negative value or 0, so 0 isn't "lowest".

## How to find it in the exam
1. `k get priorityclass` shows the GLOBAL-DEFAULT column. All `false` = no global default.
2. `k explain priorityclass.globalDefault`: "the default priority for pods that do not have any priority class. Only one PriorityClass can be marked as `globalDefault`." (The zero fallback is on the docs page, and the dry-run below shows it.)
3. `k create priorityclass --help | grep -A1 -- '--global-default='` shows `--global-default=false`.
4. Docs: Pod Priority and Preemption → PriorityClass → "globalDefault".

## Example
Checked with `--dry-run=server` (no global default in the cluster):
```bash
k run p0 --image=busybox:1.37 -n w05 --dry-run=server -o jsonpath='{.spec.priorityClassName}|{.spec.priority}{"\n"}' -- sleep 1
# → |0        (no class name, priority 0)
```
Making a global default:
```bash
k create priorityclass normal --value=100 --global-default=true --description="default for everyone"
```

## Check
```bash
k get priorityclass                       # who is GLOBAL-DEFAULT true?
k -n <ns> get pod <p> -o jsonpath='{.spec.priorityClassName}|{.spec.priority}{"\n"}'
```

## Exam traps
- "Not global default" in a task = leave `--global-default` out (it defaults to false).
- A second class with `globalDefault: true` is rejected at creation. If two ever exist (a race), the smaller value wins.
- Pods without a class get 0, so a class with value 1000 still outranks them.

## Related
- Lab 02-05 Taints, tolerations, PriorityClass (Q3)
- kb/workloads-scheduling/never-set-spec-priority-yourself-mean-isn-t-using.md
- 02 quiz Q15 (globalDefault)

## Also asked as
- What priority does a pod get when no PriorityClass is the global default? Is priority 0 the default priority? (2026-11-28)
- what do u means without a default? default priority does not exist until we create? and u tell without default priority is 0, in that case priority 0 is default priority? (2026-11-28)
