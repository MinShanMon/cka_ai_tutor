# Lab 05-13 · Troubleshoot: scheduler and controller-manager (15 min) · DESTRUCTIVE

**Goal:** tell "no controller" apart from "no scheduler" by its symptoms, then fix both static pods.
**Docs:** https://kubernetes.io/docs/concepts/overview/components/ · https://kubernetes.io/docs/reference/command-line-tools-reference/kube-scheduler/

## Task
Deployment `t13/web` (2 replicas) was created, but nothing happens: no ReplicaSet, no pods.

1. Find out which control-plane components are broken and fix their manifests on the control-plane node.
2. `t13/web` must end up with **2/2** ready pods.
3. Write the name of the component that creates ReplicaSets and Pods for a Deployment to `~/cka-answers/t13-component.txt`. Use the binary name, e.g. `kube-proxy`.

Stuck? Run `reset-lab.sh 05 13`.
