# Lab 04-03 · Volume types and volume expansion (15 min)

**Goal:** pick the right ephemeral volume type and expand a PVC.
**Docs:** https://kubernetes.io/docs/concepts/storage/volumes/#emptydir · https://kubernetes.io/docs/concepts/storage/projected-volumes/ · https://kubernetes.io/docs/concepts/storage/persistent-volumes/#expanding-persistent-volumes-claims

## Task (namespace `s03`)
1. Pod `shared` with two busybox:1.37 containers:
   - `writer` runs `sh -c 'while true; do date >> /cache/log; sleep 2; done'`
   - `reader` runs `sh -c 'tail -F /cache/log'`
   - both share an **emptyDir** mounted at `/cache`, backed by **memory**, with a size limit of `64Mi`
2. Pod `bundle` (busybox:1.37, `sleep 3600`, label `tier=backend`) with **one projected volume** at `/etc/bundle` containing:
   - key `app.conf` from ConfigMap `cfg`
   - key `token` from Secret `sec`
   - the pod's labels as file `labels` (downward API)
3. Expand PVC `grow` from 100Mi to **200Mi**. Its StorageClass `growable` doesn't allow expansion yet; fix that first.
