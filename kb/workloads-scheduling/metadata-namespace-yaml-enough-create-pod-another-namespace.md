---
question: "Is metadata.namespace in the YAML enough to create a pod in another namespace?"
domain: workloads-scheduling
tags: namespace, metadata.namespace, -n, --namespace, context, configmap, secret, pod, apply, createcontainerconfigerror, failedmount
k8s: "1.37"
source: model + checked on the local v1.37.2 cluster (--dry-run=server, a real pod in a scratch namespace)
refs: https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/, https://kubernetes.io/docs/concepts/configuration/configmap/#configmaps-and-pods
created: 2026-11-26
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 1
---

# Is metadata.namespace in the YAML enough to create a pod in another namespace?

## Answer
**For where the pod lands: yes.** `metadata.namespace: w01`, next to `name:`, puts the pod in `w01`. You don't need `-n`.

**For the pod to work: no, not if it uses ConfigMaps or Secrets.** A pod can only read ConfigMaps and Secrets **in its own namespace**. `configMapKeyRef`, `secretRef` and the volumes have no namespace field. If `app-config` and `db-creds` exist only in `w02`, a pod in `w01` won't start. You have to create them in `w01` too.

Which namespace wins:

| `metadata.namespace` in file | `-n` on the command line | Result |
|---|---|---|
| `w01` | — | `w01` |
| `w01` | `w01` | `w01` |
| `w01` | `w02` | **error**: `the namespace from the provided object "w01" does not match the namespace "w02"` |
| — | `w01` | `w01` |
| — | — | the **context's default namespace** (`k config get-contexts`, NAMESPACE column) |

## How to find it in the exam
1. `k config get-contexts` shows the NAMESPACE column. If it isn't `default`, a file without a namespace goes there silently.
2. `k explain pod.metadata.namespace` says the field is a `<string>` under `metadata`, where an empty value means "default".
3. `k api-resources --namespaced=true | grep -E 'configmaps|secrets'` shows both are namespaced, so a pod only sees its own namespace's copies.
4. `k run app --image=busybox:1.37 -n w01 $do …` writes `namespace: w01` into the generated YAML for you.
5. Docs page: kubernetes.io → Concepts → Overview → Objects In Kubernetes → Namespaces.

## Example
```yaml
metadata:
  labels:
    run: app
  name: app
  namespace: w01        # 2 spaces, sibling of name/labels
```
The pod's ConfigMap and Secret must exist in w01 too:
```bash
k -n w01 create cm app-config --from-literal=APP_MODE=prod --from-literal=APP_PORT=8080 --from-file=$HOME/cka-labs/w02/settings.ini
k -n w01 create secret generic db-creds --from-literal=username=admin --from-literal='password=S3cr3t!'
k apply -f app.yaml
```

## Check
```bash
k -n w01 get pod app
k -n w01 get cm,secret
```
Missing ConfigMap/Secret (seen on v1.37.2): the pod stays `ContainerCreating`, and `describe` shows `FailedMount … configmap "app-config" not found` / `secret "db-creds" not found`. With env only (no volumes), it shows `CreateContainerConfigError`.

## Exam traps
- `--dry-run=server` **passes** even when the ConfigMap/Secret is missing, because references are only checked when the kubelet starts the pod. Always check `get pod` after applying.
- A file with `namespace: w01` + `-n w02` is an error, not an override.
- With no namespace in the file and no `-n`, the context default is used. In the lab sandbox that's the lab namespace, but on the exam it's whatever the task's context sets. Set it in the file **or** pass `-n`, every time.
- Copying with `k get cm app-config -n w02 -o yaml` drags `namespace`, `uid`, `resourceVersion` along. It's faster to re-run `k create cm … -n w01`.
- The lab checker only looks at the namespace the task names. Doing the lab in another namespace is good practice, but it won't pass.

## Related
- Lab 02-02 ConfigMaps and Secrets (namespace w02)
- kb/workloads-scheduling/env-vs-envfrom.md
- kb/storage/volume-vs-volumemount.md

## Also asked as
- I want to use the namespace w01, in that case I just put namespace udner metadata is enough? (2026-11-26)
