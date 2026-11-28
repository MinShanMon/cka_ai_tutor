---
question: "Why does k create deploy set the label app=<name>, and should I keep it when the task doesn't ask for a label?"
domain: workloads-scheduling
tags: label, labels, app label, selector, matchLabels, deployment, k create deploy, pod template labels, recommended labels
k8s: "1.37"
source: model + checked on the local v1.37.2 cluster (k create deploy / k expose dry-run, k explain deploy.spec.selector)
refs: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#selector, https://kubernetes.io/docs/concepts/overview/working-with-objects/common-labels/
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 1
---

# Why does k create deploy set the label app=<name>, and should I keep it when the task doesn't ask for a label?

## Answer
You didn't set it. `k create deploy fast` writes `app: fast` **automatically**, in three places, because a Deployment can't exist without a selector:

```yaml
metadata:
  labels:
    app: fast          # 1. label on the Deployment itself (for k get deploy -l)
spec:
  selector:
    matchLabels:
      app: fast        # 2. "my pods are the ones with app=fast"
  template:
    metadata:
      labels:
        app: fast      # 3. stamped on every pod; MUST match 2
```

The ReplicaSet counts the pods whose labels match the selector. That's how it knows "2 of 2". Labels are the only link between objects. Kubernetes never links them by name:

```
Deployment fast ──selector app=fast──► pods (app=fast)
Service         ──selector app=fast──► same pods   (k expose deploy fast copies it)
NetworkPolicy / podAntiAffinity / k get pods -l app=fast ──► same pods
```

So, should you keep it? **Yes.** When the task doesn't name a label, keep the generated `app=<name>`. It's the convention, and `k expose` and the other tools reuse it. When the task **does** name a label (lab 02-04: `spread` with `app=spread`, or e.g. `tier=web`), set it in **both** the selector and the template labels. Other generators: `k run x` sets `run=x`, and `k create job/cronjob` set their own labels.

In real clusters the recommended labels are `app.kubernetes.io/name`, `…/instance`, `…/version`, `…/component`, `…/part-of` and `…/managed-by`. In the exam, plain `app=…` is fine unless the task says otherwise.

## How to find it in the exam
1. `k create deploy --help | grep -i label` returns nothing: there's no `--labels` flag. To change labels, edit the `$do` YAML (selector + template), or label the Deployment object afterwards with `k label deploy`.
2. `k explain deploy.spec.selector`: "Label selector for pods … It must match the pod template's labels."
3. `k get deploy,pods --show-labels -n <ns>` shows what you got.

## Example
```bash
k create deploy fast --image=nginx:1.30-alpine --replicas=2 -n w04 $do > fast.yaml   # app: fast x3
k -n w04 get pods -l app=fast                                                         # select by it
k -n w04 expose deploy fast --port=80 $do | grep -A1 selector:                        # service reuses app: fast
```

## Check
```bash
k -n w04 get deploy,pods --show-labels
```
The Deployment shows `app=fast`, and the pods show `app=fast,pod-template-hash=…` (the hash is added by the ReplicaSet).

## Exam traps
- If the selector and template labels differ, the API rejects it: `selector does not match template labels`.
- `spec.selector` is **immutable** once the Deployment exists. To change it, delete and recreate.
- Changing only `metadata.labels` (the Deployment's own) doesn't change which pods it owns.
- A bare pod you create with matching labels (`app=fast`) gets counted by the ReplicaSet, which may delete a pod to get back to 2. Don't reuse a Deployment's labels on other pods.
- If the task asks for a label on "the pods" of a Deployment, it means the **template** labels, not `metadata.labels`.

## Related
- Lab 02-04 node affinity (Q3 `fast`, Q4 `spread` with `labelSelector app=spread`)
- kb/exam-tips/l-label-selector-w-watch-k-get-pods-l-app-slow-w.md (selecting by label with -l)
- Lab 02-01 Rolling updates (pod-template-hash, ReplicaSets)

## Also asked as
- Why does k create deploy set the label app=<name>, and should I keep it when the task doesn't ask for a label? (2026-11-28)
- in the deployment I saw that label is set as fast and in question did not ask to set the label as fast. So, it is the best practice to make label name with the same deployment name if question did not ask? then i future we can do some reference? (2026-11-28)
