# Lab 04-01 · PV and PVC: access modes, reclaim policy (15 min)

**Goal:** bind claims to the right static volumes and walk a PV through its life cycle.
**Docs:** https://kubernetes.io/docs/concepts/storage/persistent-volumes/ · https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/

## Task
1. Create PV `pv-data`: 1Gi, `ReadWriteOnce`, reclaim `Retain`, storageClassName `manual`, hostPath `/mnt/cka-s01/data`.
2. Create PV `pv-shared`: 2Gi, `ReadWriteMany`, reclaim `Retain`, storageClassName `manual`, hostPath `/mnt/cka-s01/shared`.
3. In namespace `s01`, create PVC `data-claim` (500Mi, RWO, class `manual`). It must bind to **`pv-data`**, not to the existing 600Mi decoy `pv-small`.
4. In `s01`, create PVC `shared-claim` (1Gi, RWX, class `manual`), and pod `reader` (busybox:1.37, `sleep 3600`) mounting PVC `shared-claim` at `/shared`.
5. In `s01`, create pod `writer` (busybox:1.37) that mounts PVC `data-claim` at `/data`, writes `hello` to `/data/hello.txt` and then sleeps.
6. Delete pod `s01/writer` and PVC `s01/data-claim`. Write the phase of `pv-data` at that moment to `~/cka-answers/s01-phase.txt`.
7. Make `pv-data` **Available** again **without deleting it**.
