---
question: "env vs envFrom: how does a pod read ConfigMap and Secret keys as environment variables?"
domain: workloads-scheduling
tags: env, envFrom, valueFrom, configMapKeyRef, secretKeyRef, configMapRef, secretRef, configmap, secret, environment variable
k8s: "1.37"
source: model + checked with k explain and --dry-run=server on the local v1.37.2 cluster (lab 02-02 objects); exam-wording cues from model
refs: https://kubernetes.io/docs/tasks/configure-pod-container/configure-pod-configmap/ , https://kubernetes.io/docs/concepts/configuration/secret/#using-secrets-as-environment-variables
created: 2026-11-25
updated: 2026-11-25
last_asked: 2026-11-25
times_asked: 6
---

# env vs envFrom: how does a pod read ConfigMap and Secret keys as environment variables?

## Answer
- **`env`** sets variables **one at a time**. You choose the variable name. The value is either literal (`value:`) or read from **one key** (`valueFrom.configMapKeyRef` / `valueFrom.secretKeyRef`, each with `name` + `key`).
- **`envFrom`** imports **every key** of a ConfigMap (`configMapRef`) or Secret (`secretRef`) as variables, with the key names as variable names. Optional `prefix` is put in front of each name.

| You need | Use |
|---|---|
| one key, under a name you choose (`MODE` ← `APP_MODE`) | `env` + `valueFrom.configMapKeyRef` / `secretKeyRef` |
| all keys, names = key names | `envFrom` + `configMapRef` / `secretRef` |
| a key as a **file** | a volume instead: [volume-vs-volumemount.md](../storage/volume-vs-volumemount.md) |

**Common confusion: envFrom does NOT come from the volume.** env, envFrom and volumes are three *independent* ways to read the same ConfigMap/Secret object. Each one goes straight to the object by its own `name`; none of them uses another. In lab 02-02 the Secret `db-creds` is read twice, separately: once by `envFrom.secretRef` (→ variables) and once by the volume `creds` (→ files). Deleting the volume would not remove the variables, and vice versa.

```
ConfigMap app-config ──env.valueFrom.configMapKeyRef (key APP_MODE)──► variable MODE
                     └─volumes[cfg].configMap (items settings.ini)──► volumeMounts[cfg] ──► file /etc/app/settings.ini
Secret db-creds ──────envFrom.secretRef──────────────────────────────► variables username, password
                     └─volumes[creds].secret──────────────────────────► volumeMounts[creds] ──► files /etc/creds/username, password
```
Only **volumes ↔ volumeMounts** are linked to each other (by `name`). env/envFrom have no link to them.

Env vars are read **once, at container start**. Editing the ConfigMap later doesn't change them; the pod must be recreated. Mounted files do update, except with `subPath`.

### Use cases, side by side
| Use case | Tool | Snippet |
|---|---|---|
| fixed value | `env` + `value` | `- {name: LOG_LEVEL, value: debug}` |
| one key, **renamed** | `env` + `configMapKeyRef` / `secretKeyRef` | `MODE` ← key `APP_MODE` |
| pick **a few** keys from a big object | `env`, one entry per key | `DB_PASSWORD` ← `db-creds/password` |
| pod's own info (name, namespace, node, IP) | `env` + `fieldRef` (downward API) | `POD_NAME` ← `metadata.name`, `NODE_NAME` ← `spec.nodeName` |
| container's own limits | `env` + `resourceFieldRef` | `MEM_LIMIT` ← `limits.memory` |
| **all** keys, names unchanged (12-factor app) | `envFrom` | `- configMapRef: {name: app-config}` |
| all keys, avoid name clashes | `envFrom` + `prefix` | `CFG_APP_MODE`, `CFG_APP_PORT` |
| object may not exist yet | `optional: true` on the ref | pod starts without it |
| a whole config file / certificate | volume `configMap` / `secret` | `/etc/app/settings.ini` |
| secret that rotates, app re-reads it | volume | file updates, env doesn't |
| pod labels/annotations as files | volume `downwardAPI` | `/etc/podinfo/labels` |
| several objects in one folder | volume `projected` | see volume-vs-volumemount |

Order: if the same name appears in `envFrom` and `env`, **`env` wins**. Between two `envFrom` sources, the later one wins.

All of the above passed `--dry-run=server` together on v1.37.2.

### Can envFrom replace a volume (or the other way round)?
Same data, different form: variables vs files. Which one is right depends on **what the task or the app asks for**, not on which is shorter.

| | env / envFrom (variables) | volume + volumeMount (files) |
|---|---|---|
| App reads | `$username` from its environment | `/etc/creds/username` from disk |
| Keys like `settings.ini` (a dot) | **skipped**: not a valid variable name | fine: becomes the file `settings.ini` |
| ConfigMap/Secret edited later | not seen until the pod is recreated | file updates (~1 min), except `subPath` |
| Multi-line config files | awkward | natural |
| Secret leaks via `env`, crash dumps, child processes | more exposed | less exposed |

**Real world:** yes, Kubernetes supports either, so the choice is yours. But **the app decides**: Kubernetes only delivers the data. An app that reads `os.getenv("DB_PASSWORD")` needs a variable; nginx, which reads `/etc/nginx/conf.d/*.conf`, needs a file. Common practice: simple settings (mode, port, feature flags) as env vars; whole config files and certificates as volumes; passwords and tokens preferably as files (not visible in `env` output or crash dumps, and they update on rotation). Many images accept both, e.g. `POSTGRES_PASSWORD` or `POSTGRES_PASSWORD_FILE`.

In the exam, **do exactly what the task says**: "as environment variables" → env/envFrom; "mounted at /path" or "as a file" → volume. The checker looks at that form only. In lab 02-02, verify.sh checks both the variables **and** the files `/etc/app/settings.ini` and `/etc/creds` (with `readOnly: true`), so envFrom alone fails Q3.

## Reading the exam task: which words pick the field
The words "env var" don't decide it: `env` and `envFrom` **both** make env vars. Ask: **does the task give the variable a name?**
- Task names the variable (`MODE`) → `env`, one entry per name.
- Task names only the object ("all keys of `db-creds`") → `envFrom`.
- Task gives a path ("mounted at", "as the file") → volume + volumeMount.

| Task wording | Field |
|---|---|
| "env var `MODE` from key `APP_MODE` of ConfigMap `app-config`" | `env` + `valueFrom.configMapKeyRef` |
| "env var `DB_PASS` from key `password` of Secret `db-creds`" | `env` + `valueFrom.secretKeyRef` |
| "env var `LOG_LEVEL` with value `debug`" | `env` + `value` |
| "**all keys** of …", "every key", "load the whole ConfigMap/Secret as env vars" | `envFrom` + `configMapRef` / `secretRef` |
| "… with prefix `CFG_`" | `envFrom` + `prefix` |
| "**mounted** at `/path`", "as the file `/path`", "available at `/path`" | volume + volumeMount |
| "read-only" | `readOnly: true` on the volumeMount |

The object type, not the wording, picks `configMap…` vs `secret…`.

Lab 02-02 Q3 decoded: bullet 1 says "env var" and is **`env`** (variable `MODE` is named); bullet 2 says "env vars" and is **`envFrom`** ("all keys", no names); bullets 3 and 4 say "mounted" and are **volumes** (bullet 4 adds `readOnly: true`).

## How to find it in the exam
1. `k explain pod.spec.containers.env.valueFrom` lists `configMapKeyRef`, `secretKeyRef`, `fieldRef`, `resourceFieldRef` (and `fileKeyRef`, new in recent versions).
2. `k explain pod.spec.containers.env.valueFrom.configMapKeyRef` shows `name` and `key` (`key` is `-required-`).
3. `k explain pod.spec.containers.envFrom` lists `configMapRef`, `prefix`, `secretRef`. Note it is a list: `- secretRef:`.
4. Docs: kubernetes.io → Tasks → Configure Pods and Containers → Configure a Pod to Use a ConfigMap ("Define container environment variables using ConfigMap data", "Configure all key-value pairs in a ConfigMap as container environment variables").

## Example
```yaml
    env:                       # list of single variables
    - name: MODE               # variable name in the container (your choice)
      valueFrom:
        configMapKeyRef:
          name: app-config     # which ConfigMap
          key: APP_MODE        # which key in it
    envFrom:                   # list of whole objects
    - secretRef:
        name: db-creds         # every key (username, password) → a variable
    - configMapRef:
        name: app-config
      prefix: CFG_             # optional: CFG_APP_MODE, CFG_APP_PORT, ...
```
Note the naming: in env/envFrom a Secret is referenced with `name`. Only the **volume** `secret:` uses `secretName`.

## Check
```bash
k exec app -n w02 -- env | grep -E 'MODE|username|password'
k describe pod app -n w02 | grep -A6 Environment
```
A missing ConfigMap/Secret or key → pod stuck in `CreateContainerConfigError`; `k describe pod` Events name the missing one.

## Exam traps
- `env` is a list of `- name:` items; `valueFrom` sits next to `name`, not inside it.
- Keys that aren't valid variable names (e.g. `settings.ini`) are **skipped** by envFrom, with a warning event. That's why files like settings.ini go in a volume.
- Secret reference field: `name` in `secretKeyRef`/`secretRef`, `secretName` only in the volume.
- Pods can't be edited in place for env/volumes/command. Delete and recreate: `k delete pod app -n w02 $now` then `k apply -f app.yaml`.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q3
- [volume-vs-volumemount.md](../storage/volume-vs-volumemount.md), [k-run-command-vs-args.md](k-run-command-vs-args.md)

## Also asked as
- env vs envFrom: how does a pod read ConfigMap and Secret keys as environment variables? (2026-11-25)
- explain this yaml code (pod app: env, envFrom, volumeMounts, volumes) (2026-11-25)
- I am confuse the part of env and volume and envFrom: is envFrom got from the volume mount and the volume? (2026-11-25)
- So, alternatively we can use only envFrom instead of using volume and volume mount? (2026-11-25)
- not in my lab, in the real world: can we use either env or volume? (2026-11-25)
- can you explain me more about env, envFrom and volume different use cases? (2026-11-25)
- when we see env var, we use envFrom? when we see env, we use env? (exam wording, lab 02-02 Q3) (2026-11-25)
