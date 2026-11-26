---
question: "What does kubectl patch do, e.g. k patch cm release -p '{\"data\":{\"version\":\"2.0\"}}'?"
domain: workloads-scheduling
tags: kubectl patch, patch, configmap, immutable, merge patch, strategic merge patch, json patch, --type, -p
k8s: "1.37"
source: model + checked on the local v1.37.2 cluster (demo ConfigMap in w02, deleted after)
refs: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/update-api-object-kubectl-patch/, https://kubernetes.io/docs/concepts/configuration/configmap/#configmap-immutable
created: 2026-11-26
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 2
---

# What does kubectl patch do, e.g. k patch cm release -p '{"data":{"version":"2.0"}}'?

## Answer
`k patch` changes **only the fields you send**, on an object that already exists, in one command, without opening an editor or a file. Everything you don't mention stays as it is.

Read the example piece by piece:

| Part | Meaning |
|---|---|
| `k -n w02` | in namespace w02 |
| `patch cm release` | change the existing ConfigMap named `release` |
| `-p '…'` | the patch: a small JSON (or YAML) shaped like the object, holding only the changed part |
| `{"data":{"version":"2.0"}}` | "under `data`, set `version` to `"2.0"`" |

The patch is **merged** into the object. The default `--type=strategic` behaves like a plain merge for ConfigMaps:
- A key you send replaces the old value: `version: 1.0` → `2.0`.
- A new key is added: `{"data":{"extra":"x"}}`.
- `null` deletes a key: `{"data":{"extra":null}}`.
- Keys you don't send are untouched.

In lab 02-02 Q4, the command is a **test**: if `release` is immutable, the API must **refuse** it.

| ConfigMap | Result of the patch |
|---|---|
| mutable (no `immutable: true`) | `configmap/release patched`, and the version is now 2.0, **so the task fails** |
| `immutable: true` | `The ConfigMap "release" is invalid: data: Forbidden: field is immutable when \`immutable\` is set` |

Immutability is one-way. Patching `{"immutable":false}` gives the same Forbidden error. The only way back is `k delete cm` and create it again.

## How to find it in the exam
1. `k patch --help | grep -B1 -- "-p '"` shows the examples with their comments, e.g. `kubectl patch node k8s-node-1 -p '{"spec":{"unschedulable":true}}'`. Notice that the JSON mirrors the YAML path `spec.unschedulable`.
2. `k patch --help | grep -A1 -- '--type='` shows `one of [json merge strategic]`, with `strategic` as the default.
3. The three types:
   - `strategic` (default): merges lists by key, e.g. containers by `name`.
   - `merge`: replaces whole lists.
   - `json`: a list of ops, `[{"op":"replace","path":"/spec/replicas","value":3}]`.
4. Docs page: kubernetes.io → Tasks → Manage Kubernetes Objects → Update API Objects in Place Using kubectl patch.

## Example
```bash
k -n w02 patch cm release -p '{"data":{"version":"2.0"}}'                 # change one key
k -n w02 patch cm release -p '{"data":{"version":"2.0"}}' --dry-run=server # test it without changing anything
k -n w01 patch deploy web -p '{"spec":{"replicas":3}}'                      # same idea, other objects
k -n w02 patch cm release -p '{"immutable":true}'                           # make an existing CM immutable (one-way)
```
JSON ↔ YAML: `{"data":{"version":"2.0"}}` is the same as
```yaml
data:
  version: "2.0"
```

## Check
```bash
k -n w02 get cm release -o jsonpath='{.immutable}/{.data.version}{"\n"}'
```
Lab 02-02 wants `true/1.0`. `/2.0` means the CM wasn't immutable and the test patch changed it.

## Exam traps
- Use single quotes around the JSON so the shell leaves the `"` alone. JSON needs double quotes inside.
- Values in `data` are strings, so write `"2.0"`, not `2.0`.
- A "can't be changed" check that you run for real **changes the object if you got it wrong**. Test with `--dry-run=server` first, or recreate the object afterwards.
- `k patch` only works on an existing object. Use `k create`/`k apply` to create one.
- Pods: most of `spec` can't be patched (`Forbidden: pod updates may not change fields other than …`). Image, tolerations and activeDeadlineSeconds can.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q4 (immutable ConfigMap `release`)
- kb/workloads-scheduling/pod-yaml-have-restartpolicy-value-need.md (pods can't be changed live)

## Also asked as
- what is this cli do? k -n w02 patch cm release -p '{"data":{"version":"2.0"}}' (2026-11-26)
- what is the purpose of q4? (2026-11-26)
