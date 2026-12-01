---
question: "What does 'on that node' mean in a static pod task, and how do I find the kubelet's staticPodPath?"
domain: workloads-scheduling
tags: static pod, staticPodPath, kubelet, config.yaml, ssh node, mirror pod, node-level task
k8s: "1.37"
source: model + repo (labs/06-static-pods/setup.sh, verify.sh) + checked on cka-w1 (v1.37.2)
refs: https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/, https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 2
---

# What does 'on that node' mean in a static pod task, and how do I find the kubelet's staticPodPath?

## Answer
"That node" is the node named in the task's first line: *"The node is in `~/.cka-tutor/session/w06-node`"*. In lab 02-06 that file says `cka-w1`. "On that node" means **log in to that machine** (ssh) and look there, not run `kubectl` from your laptop.

Why you have to log in: `staticPodPath` is a **kubelet** setting. The kubelet is a program running on each node, with its own config file on that node's disk. The API server doesn't hold this setting, so `kubectl` can't show it. Every node has its own kubelet and its own path, which is why the task names one node.

```
 your Mac (kubectl machine)            cka-w1 (that node)
 ~/cka-answers/w06-path.txt  ◄──────── /var/lib/kubelet/config.yaml
   (write the answer here)               staticPodPath: /etc/kubernetes/manifests
                                         (read it here)
```
"Your kubectl machine" = where you run `k` and where the checker reads `~/cka-answers/` (the Mac in the local lab). In the exam it's the host you start on, and you `ssh <node>` from there and `exit` back.

## How to find it in the exam
1. Which node: the task names it (exam: "on node `node01`"; lab: `cat ~/.cka-tutor/session/w06-node`).
2. Go there: `ssh cka-w1`. On the Mac lab, ssh names only resolve inside the VMs, so first `multipass shell cka-cp`, then `ssh cka-w1` (or `multipass shell cka-w1`).
3. Find the kubelet's config file from its command line: `ps aux | grep kubelet | grep -o -- '--config=[^ ]*'` → `--config=/var/lib/kubelet/config.yaml`.
4. Read the field: `sudo grep -i staticpod /var/lib/kubelet/config.yaml` → `staticPodPath: /etc/kubernetes/manifests`.
5. If it's not in the file, look for the old flag: `systemctl cat kubelet | grep -i manifest` (`--pod-manifest-path`).
6. `exit` back to the kubectl machine and write the answer file there.
7. Docs: kubernetes.io → Tasks → Configure Pods and Containers → Create static Pods.

## Example
```bash
cat ~/.cka-tutor/session/w06-node                      # cka-w1 (on the Mac)
multipass shell cka-cp                                 # Mac lab only; the exam starts you on a host
ssh cka-w1                                             # "on that node"
sudo grep -i staticpod /var/lib/kubelet/config.yaml    # staticPodPath: /etc/kubernetes/manifests
exit; exit                                             # back to the Mac
echo /etc/kubernetes/manifests > ~/cka-answers/w06-path.txt
```

## Check
```bash
cat ~/cka-answers/w06-path.txt     # /etc/kubernetes/manifests  (on the kubectl machine, not the node)
```

## Exam traps
- Writing the answer file on the node instead of the kubectl machine: the grader looks where the task says.
- Assuming `/etc/kubernetes/manifests`: it's the kubeadm default, but the exam can change it. Read the file.
- Reading the path on the wrong node: each kubelet has its own config.
- `ssh cka-w1` from the Mac fails with "Could not resolve hostname": go through `cka-cp` first.
- The config file is root-readable only: use `sudo`.

## Related
- Lab 02-06 Static pods, Q1 (and Q2: put the manifest in that directory)
- kb/exam-tips/lab-task-says-worker-without-naming-node-chosen.md (how the lab picks the node and writes it to a file)
- local-lab/README.md "Daily use" (multipass shell cka-cp, then ssh cka-w1)

## Also asked as
- What does 'on that node' mean in a static pod task, and how do I find the kubelet's staticPodPath? (2026-12-01)
- I don't understand question. 1. On that node, find the kubelet's staticPodPath. Write it to ~/cka-answers/w06-path.txt on your kubectl machine. what is the meaning of on that node? how u define on that node means cka-w1 (2026-12-01)
