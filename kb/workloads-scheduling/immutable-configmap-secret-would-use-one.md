---
question: "What is an immutable ConfigMap (or Secret), and why would you use one?"
domain: workloads-scheduling
tags: immutable, configmap, cm, secret, immutable: true, kubelet watch, versioned configmap
k8s: "1.37"
source: model + k explain (pod.spec, configmap, secret) on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/configuration/configmap/#configmap-immutable, https://kubernetes.io/docs/concepts/configuration/secret/#secret-immutable
created: 2026-11-26
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 2
---

# What is an immutable ConfigMap (or Secret), and why would you use one?

## Answer
`immutable: true` is a top-level field on a ConfigMap or Secret. Once it is set, the API server rejects any change to `data` / `binaryData`. Only metadata (labels, annotations) can still change. It is one-way: you can't set it back to false. The only way to change the data is to delete the object and create it again.

Why it exists:

| Reason | What it means |
|---|---|
| Safety | Nobody can change config under running pods by accident (`k edit`, a stray `k apply`, a bad script). A bad config change is a common cause of outages. |
| Performance | The kubelet normally **watches** every ConfigMap/Secret that its pods mount, so it can update the files. For immutable ones it stops watching. With thousands of pods that's a lot less load on the kube-apiserver. |
| Predictable rollouts | Every pod that uses `release` sees exactly the same data, forever. |

The usual pattern is a **versioned name**: `release-v1` (immutable) → for a change, create `release-v2` and point the Deployment at it. Changing the pod template starts a rolling update, and a rollback (`k rollout undo`) points the pods back at `release-v1`, which still exists unchanged.

```
mutable CM:    edit data ──► mounted files change in running pods (env vars don't)
immutable CM:  edit data ──► Forbidden. New config = new CM name + update the Deployment
```

### Where it lives: on the ConfigMap, never on the pod
`immutable` is a field of the **ConfigMap** (or Secret) object, at the top level next to `data`. A Pod has no such field. `k explain pod.spec | grep -i immut` only finds the word inside descriptions ("This field is immutable"), which means "can't be changed after the pod is created". That's a different thing. The pod doesn't change at all: it references the CM by name, as before.

Full flow (lab 02-02 names):
```
1. create CM     k create cm release ... $do > release.yaml
                 add  immutable: true   (top level of the CM)
                 k apply -f release.yaml          → API server stores it, locked
2. pod uses it   env.valueFrom.configMapKeyRef / envFrom / volumes.configMap.name: release
                 (no immutable anywhere in the pod)
3. pod starts    kubelet reads release once → env vars + files
                 sees immutable=true → no watch on release
4. someone edits k patch/edit/apply on release → API server: Forbidden, field is immutable
                 pods keep running with version 1.0
5. real change   create release-v2 → change the pod/Deployment to reference release-v2
                 → Deployment rolls out new pods; old release stays for rollback
                 (or: delete release, recreate it, recreate the pods that use it)
```

Lab 02-02 Q4 exists to teach that **`k create cm` has no flag for this**. You have to find the field with `k explain` and add it in YAML (or with `k edit` / `k patch`).

## How to find it in the exam
1. `k create cm --help | grep -i immut` returns nothing, so there's no flag. Generate YAML with `$do` instead.
2. `k explain configmap` lists top-level fields. Look for the `<boolean>` whose description says data "cannot be updated". `k explain configmap.immutable` gives: "Immutable, if set to true, ensures that data stored in the ConfigMap cannot be updated (only object metadata can be modified)."
3. Same field on Secrets: `k explain secret.immutable`.
4. Docs: kubernetes.io → Concepts → Configuration → ConfigMaps → "Immutable ConfigMaps".

## Example
```bash
k -n w02 create cm release --from-literal=version=1.0 $do > release.yaml
```
```yaml
apiVersion: v1
data:
  version: "1.0"
immutable: true        # top level, next to data/kind, not inside data or metadata
kind: ConfigMap
metadata:
  name: release
  namespace: w02
```
Make an **existing** CM immutable (allowed, one-way):
```bash
k -n w02 patch cm release -p '{"immutable":true}'
```

## Check
```bash
k -n w02 get cm release -o jsonpath='{.immutable}/{.data.version}{"\n"}'   # true/1.0
k -n w02 patch cm release -p '{"data":{"version":"2.0"}}' --dry-run=server   # Forbidden: field is immutable
```

## Exam traps
- No `--immutable` flag on `k create cm` / `k create secret`.
- Put the field at the top level. Under `data:` it fails (values must be strings). Under `metadata:` it's an unknown field.
- If you test "can't be changed" with a real patch **before** setting immutable, the patch succeeds and changes the data. Use `--dry-run=server` for the test, or fix the data back.
- You can't undo it. To change the data, delete and recreate, and recreate pods that mount it.
- Secret values are base64-encoded, not encrypted. Immutable doesn't add secrecy.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q4 (immutable ConfigMap `release`)
- kb/workloads-scheduling/kubectl-patch-e-g-k-patch-cm-release-p-data-version-2-0.md (the test patch)
- Lab 02-01 Rolling updates (a new CM name + pod template change = rollout)

## Also asked as
- What is an immutable ConfigMap (or Secret), and why would you use one? (2026-11-26)
- what is the purpose of q4? (2026-11-26)
- immutable: true is set in pod or in cm? explain me full flow (2026-11-26)
