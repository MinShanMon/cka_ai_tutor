---
question: "What does a LimitRange cover, and how is it different from a ResourceQuota?"
domain: workloads-scheduling
tags: limitrange,limits,requests,default,defaultrequest,max,min,resourcequota,namespace
k8s: "1.37"
source: model (describe output and error text tested on the lab cluster, v1.37.2)
refs: https://kubernetes.io/docs/concepts/policy/limit-range/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 1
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
