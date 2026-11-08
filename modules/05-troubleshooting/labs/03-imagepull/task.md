# Lab 05-03 · Troubleshoot: ImagePullBackOff (10 min)

**Goal:** read pull errors and fix image references quickly with `kubectl set image`.
**Docs:** https://kubernetes.io/docs/concepts/containers/images/

## Task (namespace `t03`)
None of these Deployments become ready. Fix the image references so all pods are Running.

| Deployment | The image it should run |
|---|---|
| `frontend` | nginx 1.30 on Alpine |
| `backend` | httpd 2.4 on Alpine, from Docker Hub |
| `worker` | its init container should use busybox 1.37 |

Write the pull error **reason** of the `worker` pod's init container (the `waiting.reason` that Kubernetes shows) to `~/cka-answers/t03-reason.txt`. Do this *before* you fix it, or read it from the events.
