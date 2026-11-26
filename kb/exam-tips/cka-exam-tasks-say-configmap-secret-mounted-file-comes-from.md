---
question: "Do CKA exam tasks say which ConfigMap or Secret a mounted file comes from?"
domain: exam-tips
tags: exam wording, task wording, configmap, secret, volume, mount, key, implicit, cka exam
k8s: "1.37"
source: model (public CKA format: Linux Foundation candidate handbook, curriculum); real exam tasks are under NDA
refs: https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2 , https://github.com/cncf/curriculum
created: 2026-11-26
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 1
---

# Do CKA exam tasks say which ConfigMap or Secret a mounted file comes from?

## Answer
Usually **yes**. CKA tasks are self-contained and name every object you need: the namespace, the ConfigMap or Secret, the key when only one is needed, and the target path. Each task is graded on its own, often on a different cluster or host, so a task almost never relies on something you made in a *different* task.

Two things still happen, so practise them anyway:
- **Steps inside one task build on each other.** "Create ConfigMap X from file F. Then create pod P that mounts it at /path." The second step says "it", meaning the object from step 1.
- **The object already exists.** "ConfigMap `web-conf` exists in namespace `prod`. Mount it…", or a troubleshooting task where you have to find what's there. Then `k describe cm` or `k get cm,secret` is how you learn the keys.

Lab 02-02 Q3 is **less explicit than a typical exam task**: it names the key `settings.ini` but not the ConfigMap, and expects you to remember Q1. A typical exam phrasing would be closer to:
> Mount the key `settings.ini` of ConfigMap `app-config` as the file `/etc/app/settings.ini`.

| Wording you see | What it means |
|---|---|
| "Secret `db-creds` mounted at `/etc/creds`" | whole object → every key becomes a file |
| "key `settings.ini` of ConfigMap `app-config` as the file …" | one key → volume with `items` (or `subPath`) |
| "file `settings.ini`" with no object named | it's a key in a ConfigMap/Secret named earlier in the same task, or one that already exists: look it up |
| "a ConfigMap already exists …" | inspect it first: `k describe cm <name>` |

## How to find it in the exam
1. Read the whole task before typing, and underline every name: the namespace, the object, the key, the path.
2. If a file is named with no source, list the keys of the objects in that namespace:
   `k -n <ns> get cm,secret -o yaml | grep -E '^    (<file>|name):'`. The key's line comes just before the `name:` of the object that holds it.
3. Docs: kubernetes.io → Tasks → Configure Pods and Containers → Configure a Pod to Use a ConfigMap → "Add ConfigMap data to a Volume" / "Add ConfigMap data to a specific path in the Volume".

## Example
```bash
k -n w02 describe cm app-config          # Data: APP_MODE, APP_PORT, settings.ini
k -n w02 get cm,secret -o yaml | grep -E '^    (settings\.ini|name):'
#     settings.ini: |
#     name: app-config        ← the key belongs to this object
```

## Check
After mounting: `k -n <ns> exec <pod> -- cat <path>` prints the key's content.

## Exam traps
- Don't use `hostPath` for a file that the task gave to `--from-file`: that file isn't on the nodes.
- Don't skip context switching: each task starts with its own `ssh` / context line. Run it first, or you'll look for the object on the wrong cluster.
- If something looks underspecified, re-read the task's earlier steps and check which objects already exist before you guess.

## Related
- [Volume vs volumeMount](../storage/volume-vs-volumemount.md): the "task doesn't name the type" section.
- Lab 02-02 ConfigMaps and Secrets, Q1 + Q3.

## Also asked as
- but question never mention about the settings.ini is a key of app-config. CKA exam question also ask like that? (2026-11-26)
