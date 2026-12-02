---
question: "What does a LimitRange cover, and how is it different from a ResourceQuota?"
domain: workloads-scheduling
tags: limitrange,limits,requests,default,defaultrequest,max,min,resourcequota,namespace
k8s: "1.37"
source: model (describe output, error text and the 2-CPU cases tested on the lab cluster, v1.37.2)
refs: https://kubernetes.io/docs/concepts/policy/limit-range/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 5
---

# What does a LimitRange cover, and how is it different from a ResourceQuota?

## Answer
A LimitRange is a per-namespace rule that is checked against **each container (or pod, or
PVC) on its own**, never the namespace total. It does two jobs when an object is created:
1. **Fill in defaults:** a container with no limit gets `default`; with no request it gets
   `defaultRequest`.
2. **Enforce bounds:** each container must be within `min`/`max` (and
   `maxLimitRequestRatio`), or the pod is rejected.

| Field | Covers | Example (lab 02-07) |
|---|---|---|
| `type` | what it applies to: `Container`, `Pod` (sum of its containers), `PersistentVolumeClaim` (storage size) | `Container` |
| `default` | the default **limit** (name trap) | cpu 500m, memory 256Mi |
| `defaultRequest` | the default **request** | cpu 100m, memory 128Mi |
| `max` / `min` | upper / lower bound per container | max cpu 1, memory 1Gi |
| `maxLimitRequestRatio` | limit ÷ request may not exceed this | – |

LimitRange vs ResourceQuota: the LimitRange is the "per plate" rule (max 1 CPU per container,
default soup); the ResourceQuota is the namespace budget (2 CPU of requests in total). A
container can pass the LimitRange and still be rejected by the quota, and the other way
round. The LimitRange runs first, so it also makes pods without resources acceptable to a
quota that requires `requests.*`/`limits.*`.

```
pod ─▶ LimitRange: fill defaults ─▶ validation: request ≤ limit ─▶ LimitRange: min/max ─▶ ResourceQuota: total ─▶ saved
```

## Worked case: a 2-CPU container (tested on v1.37.2)
Namespace `w07` has LimitRange max cpu 1 per container and a quota of requests.cpu 2 (600m used).
Both objects are **namespaced**: they only act on pods created in `w07`.

| Pod | Where | Result |
|---|---|---|
| 1 container, cpu 2 | `w07` | ❌ `maximum cpu usage per Container is 1, but limit is 2` (LimitRange, even if the quota had room) |
| 2 containers, cpu 1 each | `w07` | passes LimitRange (per container), ❌ `exceeded quota: team-quota, requested: requests.cpu=2, used: requests.cpu=600m, limited: requests.cpu=2` |
| 1 container, cpu 2 | `default` (no LimitRange/quota) | ✅ API accepts it, but then **Pending**: `0/3 nodes are available: 1 node(s) had untolerated taint(s), 2 Insufficient cpu` (2-CPU nodes, some CPU already requested) |
| 1 container, cpu 2, **no `-n`** | the context's namespace | whatever that namespace has. After `k config set-context --current --namespace=w07`, no `-n` means `w07` → ❌ LimitRange |

Two separate gates: the API server (LimitRange, quota) decides whether the pod is **created**;
the scheduler (node allocatable minus requests already placed) decides whether it **runs**.

## How to find it in the exam
1. No `k create limitrange`. `k api-resources | grep -i limitrange` → `limitranges  limits  v1  true  LimitRange`.
2. `k explain limitrange.spec.limits`: `<[]LimitRangeItem>` (list), `type -required-`, and
   the description of each map tells default limit from default request.
3. Docs: kubernetes.io → Concepts → Policies → Limit Ranges (copy the example YAML).

## Example
```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: container-limits
  namespace: w07
spec:
  limits:
  - type: Container
    default:            # default LIMIT
      cpu: 500m
      memory: 256Mi
    defaultRequest:     # default REQUEST
      cpu: 100m
      memory: 128Mi
    max:                # per container ceiling
      cpu: "1"
      memory: 1Gi
```

## Check
`k -n w07 describe limitrange container-limits`:
```
Type        Resource  Min  Max  Default Request  Default Limit
Container   cpu       -    1    100m             500m
Container   memory    -    1Gi  128Mi            256Mi
```
A pod created with no resources gets these values and the annotation
`kubernetes.io/limit-ranger: LimitRanger plugin set: ...`.

## Exam traps
- A LimitRange is **not cluster-wide**. Like a ResourceQuota it is namespaced
  (`k api-resources` → NAMESPACED `true` for both) and only acts in the namespace it lives in.
  A pod is never "without a namespace": no `-n` means the context's namespace
  (`k config get-contexts`, NAMESPACE column; empty = `default`). If that is the LimitRange's
  namespace, it looks as if the LimitRange applies everywhere.
- Neither one "wins": a pod must pass **both** (AND). The LimitRange only runs **first**, so
  when both would reject, you see its error. Neither can allow what the other forbids.
  | LimitRange | ResourceQuota | Result |
  |---|---|---|
  | ✅ | ✅ | created |
  | ❌ | (never checked) | rejected, LimitRange error |
  | ✅ | ❌ | rejected, `exceeded quota` |
- `default` is the default **limit**, not the default request.
- It only acts at **creation**: existing pods are not changed.
- Over `max` → `maximum cpu usage per Container is 1, but limit is 2` (the word "LimitRange"
  is not in the message). A quota error says `exceeded quota:` instead.
- Only a request above the default limit (no limit set) → `Invalid value: "2": must be less
  than or equal to cpu limit of 500m`, a validation error, not a LimitRange max error.
- A pod with no resources in a namespace with a LimitRange is Burstable, not BestEffort.

## Related
- kb/workloads-scheduling/purpose-resourcequota-if-requests-limits-already-set-pod.md
- Lab 02-07 resources-quota (session pack 03).

## Also asked as
- how about the limit range is it cover what? (2026-12-02)
- right now we have name space resourcequota and limitrange. limit range is 1cpu max and resource is 3cpu. In that case I create container with 2cpu with specifying the namespace with resourcequota. Then will it work? if no name space will not wokr? (2026-12-02)
- So, limitRange always win over resourceqouta? (2026-12-02)
- LimitRange overwrite is kind of happening. Because limitrange is regardless of namespace. but for the resource quota is namespace. So, if create object without namespace, no need of resourcequota check. But we create exceeding the amount of limitRange but we use namespace cannot. So, LimitRange win over resourcequota? (2026-12-02)
- so, LimitRange more smaller scope. it is under namespace and then must be container. For the resourcequota is bigger scope. (2026-12-02)
