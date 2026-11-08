# Lab 02-06 · Static pods (12 min)

**Goal:** create pods that the kubelet runs by itself, with no scheduler and no API server involved.
**Docs:** https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/

## Task
The node is in `~/.cka-tutor/session/w06-node`.

1. On that node, find the kubelet's `staticPodPath`. Write it to `~/cka-answers/w06-path.txt` on your kubectl machine.
2. Create the static pod `static-web` there: image `nginx:1.30-alpine`, label `cka-tutor=w06`, containerPort 80. It runs in namespace `default`.
3. Write the name of the **mirror pod** that appears in the API to `~/cka-answers/w06-mirror.txt`.
4. Delete the mirror pod with `kubectl delete pod`. See what happens and why. The pod must still be running at the end.
