---
question: "Do CKA exam tasks always give the image and namespace, or can a task leave details out?"
domain: exam-tips
tags: exam wording,task wording,image,namespace,underspecified,cka exam,default namespace
k8s: "1.37"
source: model (public CKA format: LF candidate handbook and exam tips, killer.sh simulator style); real exam tasks are under NDA
refs: https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad , https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 1
---

# Do CKA exam tasks always give the image and namespace, or can a task leave details out?

## Answer
For anything that is **graded**, yes: a CKA task names the host to `ssh` to, the namespace,
the object kind and name, the image (with tag), and every value the grader checks. A task
with several steps may say the namespace once at the top ("All objects in namespace
`prod`") instead of on every line.

What can be missing is what **isn't graded**: the container name, labels nobody selects on,
the command when any long-running process works. Then any sensible value is fine.

| Not stated in the task | Do this |
|---|---|
| namespace (nowhere in the task) | `default` |
| container name | anything; `k run`/`k create` pick one for you |
| image, when the pod must only exist / run | a small, common one (`nginx`, `busybox` + `sleep 3600`) |
| a value the task depends on but doesn't give | re-read the whole task, then look at what exists: `k get`, `k describe` |

Lab 02-07 Q6 ("create pod `huge` requesting cpu 2") was **less explicit than an exam task**:
it left out the image, said "requesting" when the rejection needs requests **and** limits,
and asked for "the word in the error" when the error text doesn't contain it. It now reads:
> Pod `huge` (busybox:1.37, `sleep 3600`) with requests **and** limits `cpu: 2` … write which
> policy rejected the pod, `LimitRange` or `ResourceQuota` (one word)

The namespace was given: the lab heading `## Task (namespace w07)` covers every line, like
the namespace line at the top of a multi-step exam task.

## How to find it in the exam
1. Read the whole task once before typing. Mark every name: host, namespace, kind, name, image, values.
2. Run the task's `ssh <host>` line first, then check that you're in the right place
   (`k get ns`, `k config get-contexts`).
3. If a detail seems missing, look for it at the top of the task, then in the cluster.

## Example
```bash
# Task: "In namespace w07, create Pod huge (busybox:1.37, sleep 3600) ..."
k run huge --image=busybox:1.37 -n w07 $do -- sleep 3600 > huge.yaml
# no namespace anywhere in the task → no -n (default namespace)
```

## Check
`k -n <ns> get <kind> <name>`: the object is in the namespace the task named (or `default`).

## Exam traps
- A namespace in the task's header line applies to every step below it. Use `-n` on every command.
- Don't add values the task didn't ask for that change what is graded (e.g. extra limits that change the QoS class).
- If you feel a detail is missing, it usually exists in the cluster already: look before you guess.

## Related
- kb/exam-tips/cka-exam-tasks-say-configmap-secret-mounted-file-comes-from.md (the same question for ConfigMap keys)
- kb/exam-tips/lab-task-says-worker-without-naming-node-chosen.md
- Lab 02-07 resources-quota Q6; README "Design rules" (how lab tasks are written).

## Also asked as
- in question "Try to create pod huge requesting cpu: 2 …" never told about the image or namespace. Can you explain me in cka exam this kind of question will ask without full info? (2026-12-02)
