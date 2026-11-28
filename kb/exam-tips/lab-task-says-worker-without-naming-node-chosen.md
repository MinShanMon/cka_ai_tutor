---
question: "A lab task says 'the worker' without naming it: which node is it, and how is it chosen?"
domain: exam-tips
tags: worker, node, w05-node, w04-nodes, first_worker, setup.sh, taint, lab setup, which node
k8s: "1.37"
source: repo (modules/02-workloads-scheduling/labs/05-taints-priority/setup.sh, scripts/lib.sh)
refs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_get/
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 1
---

# A lab task says 'the worker' without naming it: which node is it, and how is it chosen?

## Answer
It isn't random. The lab names the node through a **file**, because node names differ between the Mac lab (`cka-w1`, `cka-w2`) and the sandbox. Read the line under "Task": *"The worker is in `~/.cka-tutor/session/w05-node`."*

The lab's `setup.sh` picks the node and writes that file:
```
worker_nodes()  = k get nodes -l '!node-role.kubernetes.io/control-plane'   (every node that isn't a control plane)
first_worker()  = the first line of that list
setup.sh        → echo cka-w1 > ~/.cka-tutor/session/w05-node
                → prints "==> worker for this lab: cka-w1"
```
`kubectl get nodes` lists nodes **sorted by name**, so the first worker is `cka-w1` on the Mac. verify.sh reads the same file, so tainting or pinning `cka-w2` fails the checks ("gpu-job pinned with nodeSelector to cka-w1").

Lab 02-04 does the same thing with two lines in `~/.cka-tutor/session/w04-nodes` (line 1 = worker A, line 2 = worker B).

In the **real exam**, the task always names the node explicitly (e.g. "taint node `node01`") and tells you which cluster context to use. If a lab says "the worker", read it as "the node in that file".

## How to find it in the exam
1. `cat ~/.cka-tutor/session/w05-node` (lab only). Or reread the setup output line `worker for this lab: …`.
2. List the workers yourself: `k get nodes -l '!node-role.kubernetes.io/control-plane'`. The `!` means "doesn't have this label key".
3. In the exam: read the task's node name and `kubectl config use-context …` line. Never guess a node.

## Example
```bash
W=$(cat ~/.cka-tutor/session/w05-node)   # cka-w1
echo $W
k describe node $W | grep Taints
```

## Check
```bash
cat ~/.cka-tutor/session/w05-node
```
This prints the node name that verify.sh will check against.

## Exam traps
- Don't pick a node just because it's free. The checker (or exam grader) checks a specific one.
- Quote `'!node-role…'` in single quotes, or zsh/bash history expansion eats the `!`.

## Related
- Lab 02-04 nodeSelector / affinity (`w04-nodes`), lab 02-05 Taints, tolerations, PriorityClass (`w05-node`)

## Also asked as
- A lab task says 'the worker' without naming it: which node is it, and how is it chosen? (2026-11-28)
- Q1, tell to taint the worker. but it never specify which worker and your respond is set up for w1. how do u decide to set w1? just random? (2026-11-28)
