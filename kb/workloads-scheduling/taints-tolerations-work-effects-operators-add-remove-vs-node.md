---
question: "How do taints and tolerations work (effects, operators, add/remove, vs node affinity)?"
domain: workloads-scheduling
tags: taint, taints, toleration, tolerations, noschedule, noexecute, prefernoschedule, kubectl taint, tolerationSeconds, control-plane taint, dedicated node
k8s: "1.37"
source: model + kubectl taint --help and k explain pod.spec.tolerations on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/
created: 2026-11-28
updated: 2026-11-30
last_asked: 2026-11-30
times_asked: 14
---

# How do taints and tolerations work (effects, operators, add/remove, vs node affinity)?

## Answer
A **taint** sits on a **node** and repels pods. A **toleration** sits on a **pod** and lets it ignore a matching taint. A toleration only *allows* the pod onto the node. It does not *pull* the pod there. To pin a pod to a node, add nodeSelector or node affinity as well.

```
node:  key=value:effect          dedicated=gpu:NoSchedule
pod:   tolerations: key / operator / value / effect   → must match the taint
```

| Effect | New pods without toleration | Running pods without toleration |
|---|---|---|
| `PreferNoSchedule` | avoided if possible (soft) | stay |
| `NoSchedule` | not scheduled (hard) | **stay** |
| `NoExecute` | not scheduled | **evicted** (after `tolerationSeconds` if the pod tolerates it for a while) |

| Operator | Matches |
|---|---|
| `Equal` (default) | same key **and** same value |
| `Exists` | the key, any value (no `value:` field) |
| `Exists` with no key | every taint (tolerate everything) |
| empty `effect` | all effects of that key |
| `Gt` / `Lt` | numeric compare, needs feature gate TaintTolerationComparisonOperators (not exam material) |

Reading a taint into a toleration, field by field:

| Taint on node | key | value | effect | → toleration |
|---|---|---|---|---|
| `color=green:NoSchedule` | color | green | NoSchedule | `key: color`, `operator: Equal`, `value: green`, `effect: NoSchedule` |
| `node-role.kubernetes.io/control-plane:NoSchedule` | node-role.kubernetes.io/control-plane | (none) | NoSchedule | `key: node-role.kubernetes.io/control-plane`, `operator: Exists`, `effect: NoSchedule` |

Why the control-plane taint has no `=`: a taint's **value is optional**, and the node type has nothing to do with it. It depends on who wrote the taint and whether a value adds information. kubeadm adds `node-role.kubernetes.io/control-plane:NoSchedule` at `kubeadm init`, and the key name alone says it all. It mirrors the node label `node-role.kubernetes.io/control-plane=` (empty value). The task chose `dedicated=gpu` because the value says *what* the node is reserved for. Raw form (`k get node <n> -o jsonpath='{.spec.taints}'`): `{"key":"node-role.kubernetes.io/control-plane","effect":"NoSchedule"}` has no `value` field, while `{"key":"dedicated","value":"gpu","effect":"NoSchedule"}` does. You could taint a worker without a value (`k taint node cka-w1 bar:NoSchedule`) or a control plane with one.

Same rule both times. Only the value is missing in the second, so `Exists` ("key present, any value") replaces `Equal` + `value`.

The toleration's `effect:` must equal the taint's effect. A toleration for `dedicated=gpu:NoSchedule` does **not** cover `dedicated=gpu:NoExecute`. Leave `effect` out to cover every effect of that key.

NoExecute timeline (taint added at t=0 to a node with running pods):
```
pod without toleration               → evicted at once
pod tolerates, no tolerationSeconds  → stays forever
pod tolerates, tolerationSeconds: 60 → stays 60s, then evicted
```

Dedicated node pattern = taint (keep others out) + toleration (let mine in) + nodeSelector/affinity (make mine go there).

**`dedicated` is not a built-in word.** In `dedicated=gpu:NoSchedule`, `dedicated` is just a key the task chose, and `gpu` is the value. You could use `team=ml` or `foo=bar` and it would work the same. It's a naming convention taken from the Kubernetes docs ("Dedicated Nodes" use case, `kubectl taint nodes foo dedicated=special-user:NoSchedule`) that says "this node is reserved for one group of workloads". Kubernetes gives meaning only to the **effect**, plus the built-in taints under `node.kubernetes.io/` and `node-role.kubernetes.io/`.

Built-in taints: `node-role.kubernetes.io/control-plane:NoSchedule` (kubeadm control plane), and `node.kubernetes.io/not-ready` / `unreachable:NoExecute`. Every pod gets an automatic toleration for those two, with `tolerationSeconds: 300`, which is why pods leave a dead node after about 5 minutes.

## How to find it in the exam
1. `k taint --help | grep -B1 -E '^  kubectl taint'` shows each example with its comment:
   - add: `kubectl taint nodes foo dedicated=special-user:NoSchedule`
   - remove one: `kubectl taint nodes foo dedicated:NoSchedule-`
   - remove all with that key: `kubectl taint nodes foo dedicated-`
   - no value: `kubectl taint nodes foo bar:NoSchedule`
2. `k explain pod.spec.tolerations` is a `<[]Toleration>` list with fields effect (enum NoExecute/NoSchedule/PreferNoSchedule), key, operator (enum, default Equal), tolerationSeconds (NoExecute only), value.
3. See current taints with `k describe node <n> | grep -A3 Taints` (several taints continue on the next lines).
4. Docs: kubernetes.io → Concepts → Scheduling, Preemption and Eviction → Taints and Tolerations.

## Example
```bash
k taint node cka-w1 dedicated=gpu:NoSchedule      # add
k describe node cka-w1 | grep -A3 Taints          # see
k taint node cka-w1 dedicated=gpu:NoSchedule-     # remove (trailing minus)
```
```yaml
spec:
  tolerations:                    # pod spec level, sibling of containers
  - key: dedicated
    operator: Equal               # default, may be omitted
    value: gpu
    effect: NoSchedule
  - key: node-role.kubernetes.io/control-plane
    operator: Exists              # that taint has no value
    effect: NoSchedule
  nodeSelector:                   # the toleration doesn't pin, this does
    kubernetes.io/hostname: cka-w1
```

## Check
```bash
k get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key
k get pod <p> -o wide                               # which node
k describe pod <p> | grep -A5 Events               # "untolerated taint {dedicated: gpu}"
```

## Exam traps
- A toleration never blocks anything. The **taint** blocks, and the toleration **unblocks**. A control-plane toleration lets the pod run on the control plane. It doesn't keep it off.
- A toleration is not a placement rule. Without nodeSelector/affinity, the pod may land on any untainted node.
- Removing a taint needs the trailing `-`, and the key/effect must match.
- Value in the taint means `operator: Equal` + `value`. A taint without a value means `operator: Exists` (or Equal with an empty value).
- `NoSchedule` never evicts running pods. Only `NoExecute` does.
- "A taint only controls which pods may come" is true for `NoSchedule`/`PreferNoSchedule`, but **not** for `NoExecute`, which also removes pods already running.
- Removing a taint never affects running pods. It only lets new pods in again. A task line like "gpu-job must keep running" is a **constraint** (don't break it while you work), not an extra action.
- `tolerationSeconds` only works with `NoExecute`.
- Tolerations go in the **pod** spec (for a Deployment: `spec.template.spec.tolerations`), never on the node.
- `Pending` with `0/3 nodes are available: … untolerated taint` means a missing or wrong toleration.

## Related
- Lab 02-05 Taints, tolerations, PriorityClass (session pack 02)
- Lab 02-04 Q4 (`spread` tolerates the control-plane taint)
- kb/workloads-scheduling/node-affinity-there-two-three-types-required-preferred-differ.md

## Also asked as
- How do taints and tolerations work (effects, operators, add/remove, vs node affinity)? (2026-11-28)
- help me to revision about taint and toleration. (2026-11-28)
- toleration is defining to make sure that taint is accept or not ... a bit different from my understanding or still correct? (control-plane Exists snippet) (2026-11-28)
- the snippet doing what? it prevent control plane to run the pod with taint and toleration? (2026-11-28)
- So, if we don't put the toleration, it will sure run on w1 and w2 right? (2026-11-28)
- explain me effect of tolerations (2026-11-28)
- if the node don't have taint. then it is enough with key and operator only? why still need effect? (2026-11-28)
- what is the dedicate taint? (2026-11-30)
- so, when i do tolerate i use key: dedicated? but for the controlplane there is no equal sign for taint. Why cp is different form worker? (2026-11-30)
- i still confuse tain effect. it is not allow to come or allow to come? for the noschedule case. (2026-11-30)
- i dont' understand q5. is it asking to remove the taint or what? the respond never told any removal cli. (2026-11-30)
- So, what is the cli to run for q5, give step by step cli for q5 and explain why (2026-11-30)
- I want to know which part of the cli answer which part of the question (lab 02-05 Q5) (2026-11-30)
- removing the taint has no effect on running pods, so 'gpu-job must keep running' in Q5 is nonsense? what do I miss? (2026-11-30)
- what do u means pod name? help me to give all of the cli step by step to answer the question 5 (2026-11-30)
