# Lab 02-01 · Rolling updates and rollbacks (12 min)

**Goal:** control how a Deployment rolls out, record why, and recover from a bad release.
**Docs:** https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#updating-a-deployment · https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-back-a-deployment

## Task (namespace `w01`, Deployment `web`)
1. Set the rolling update strategy to `maxSurge: 1`, `maxUnavailable: 0`.
2. Update the image to `nginx:1.31-alpine`, and record the change cause `upgrade to 1.31` so that `kubectl rollout history` shows it.
3. Simulate a bad release: update the image to `nginx:9.99-broken`. Watch it get stuck, and notice that no running pods are lost.
4. Roll back to the `nginx:1.31-alpine` revision.
5. Scale to **5** replicas.
6. Write the revision number that currently runs `nginx:1.31-alpine` to `~/cka-answers/w01-revision.txt`.
