---
question: "What is a mirror pod, and what does k get pod <NAME> -o jsonpath='{.metadata.ownerReferences[0].kind}' show?"
domain: workloads-scheduling
tags: mirror pod, static pod, ownerReferences, Controlled By, config.mirror, config.source, jsonpath, owner, Node, ReplicaSet, -o jsonpath
k8s: "1.37"
source: model + run on the local v1.37.2 cluster (static-web-cka-w1, critical pods)
refs: https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/, https://kubernetes.io/docs/reference/kubectl/jsonpath/, https://kubernetes.io/docs/concepts/overview/working-with-objects/owners-dependents/
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 9
---

# What is a mirror pod, and what does k get pod <NAME> -o jsonpath='{.metadata.ownerReferences[0].kind}' show?

## Answer
A **static pod** is run by the kubelet from a file on the node. The kubelet then creates a read-only copy of it in the API so `k get pods` can show it: the **mirror pod**. Its name is `<name in the file>-<node name>`, e.g. `static-web` on `cka-w1` → `static-web-cka-w1`.

### Static pod vs mirror pod: one pod, two views
They're not two pods. "Static pod" = the real thing (file + container on the node). "Mirror pod" = its read-only entry in the API, so kubectl can see it.

```
 kubelet on cka-w1                                   API server (what kubectl sees)
 1. reads /etc/kubernetes/manifests/static-web.yaml
 2. starts the container itself  ── REAL (static pod)
 3. creates a pod object ───────────────────────────► static-web-cka-w1  (mirror pod)
                                                     ownerReferences: Node cka-w1
                                                     can't be really deleted or edited
```
| | Static pod | Mirror pod |
|---|---|---|
| What | the running pod made from a file | its copy in the API |
| Lives in | file on the node + the container | etcd / `k get pods` |
| Made by | you (put a file in staticPodPath) | the kubelet, automatically |
| Stop it | remove the file | `k delete` → comes back |

Every mirror pod has a static pod behind it, and every static pod gets a mirror (as long as the kubelet can reach the API). In the exam a task says **"static pod"** for the thing to create or fix; "mirror pod" only appears if a task wants the name you see in kubectl. Real examples: `etcd-cka-cp`, `kube-apiserver-cka-cp`, `kube-scheduler-cka-cp`, `kube-controller-manager-cka-cp` in `kube-system` are mirror pods of the control plane's static pods (files in `/etc/kubernetes/manifests` on cka-cp).

`<NAME>` in a command is a **placeholder**: replace it (including the `< >`) with the real name.

Every object records who created it in `metadata.ownerReferences`. The owner tells you what kind of pod it is:

| Pod | `ownerReferences[0].kind` | Meaning |
|---|---|---|
| `static-web-cka-w1` | `Node` | mirror of a static pod; the node (kubelet) owns it |
| `critical-575d57d5cf-…` | `ReplicaSet` | made by a Deployment's ReplicaSet |
| `k run` pod | (empty) | nobody owns it |

The command, piece by piece:
```
k -n default get pod static-web-cka-w1 -o jsonpath='{.metadata.ownerReferences[0].kind}{"\n"}'
  -n default                namespace
  -o jsonpath='...'         print only the field(s) named in the template
  {...}                     one field path, like the indent levels in -o yaml
  .metadata.ownerReferences metadata → ownerReferences
  [0]                       the first item of that list (counting starts at 0)
  .kind                     its kind field
  {"\n"}                    print a newline, so the shell prompt starts on a new line
  '...'                     single quotes: bash leaves {} [] " alone
```
It's the same as reading `-o yaml` and finding:
```yaml
metadata:
  ownerReferences:
  - apiVersion: v1
    controller: true
    kind: Node          # ← this
    name: cka-w1
```

## How to find it in the exam
0. Easiest proof that a pod is a mirror pod: `k describe pod <name> | grep -E 'Controlled By|config.mirror|config.source'` →
   `Controlled By: Node/cka-w1`, `kubernetes.io/config.mirror: <hash>`, `kubernetes.io/config.source: file`.
   A Deployment pod shows `Controlled By: ReplicaSet/...` and no config.mirror annotation.
1. `k get pods -o wide`: a name ending in `-<nodename>` is a hint for a static pod.
2. `k get pod <name> -o yaml | grep -A5 ownerReferences`: the easy way, no jsonpath needed.
3. jsonpath: build the path from the `-o yaml` indent levels; a list (`- `) needs `[0]` or `[*]`.
4. Docs: kubernetes.io → Reference → kubectl → JSONPath support.

## Example
```bash
k -n default get pod static-web-cka-w1 -o jsonpath='{.metadata.ownerReferences[0].kind}{"\n"}'   # Node
k -n default get pod static-web-cka-w1 -o yaml | grep -A5 ownerReferences                       # same, readable
```

## Check
`Node` = mirror pod. Deleting it with `k delete pod` doesn't stop it: the kubelet recreates it from the file.

## Exam traps
- Typing `<NAME>` literally: bash reads `<` as "input from a file" → error.
- Forgetting `[0]` on a list → prints nothing (or the whole list with `[*]`).
- Mirror pod name = file's `metadata.name` + `-` + node name, not just `static-web`.

## Related
- Lab 02-06 Static pods, Q3–Q4
- kb/workloads-scheduling/that-node-mean-static-pod-task-find-kubelet-s-staticpodpath.md

## Also asked as
- What is a mirror pod, and what does k get pod <NAME> -o jsonpath='{.metadata.ownerReferences[0].kind}' show? (2026-12-01)
- i don't understand the cli. what is the name? explain the question 2. k -n default get pod <NAME> -o jsonpath='{.metadata.ownerReferences[0].kind}{"\n"}' (2026-12-01)
- ya i know that is for the pod name. But i don't understand the question and your answering. (2026-12-01)
- how static pod become mirror pod. is the static pod is called mirror? so, in exam, I see mirror pod means static pod? (2026-12-01)
- so, mirror is basically meaning that happen because of static pod. (2026-12-01)
- I don't understand that question and your answer. why u answer because question what? (2026-12-01)
- I means for Q3 (Write the name of the mirror pod that appears in the API to ~/cka-answers/w06-mirror.txt) (2026-12-01)
- it just ask the name of the mirror pod. So, we just get pods and then copy the name of the pod and then use echo podname > file name. right? (2026-12-01)
- okay then how can we confirm the pod is mirror pod or not? (2026-12-01)
