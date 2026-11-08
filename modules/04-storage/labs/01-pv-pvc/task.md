# Lab 04-01 · PV and PVC: access modes, reclaim policy (15 min)

**Goal:** bind claims to the right static volumes and walk a PV through its life cycle.
**Docs:** https://kubernetes.io/docs/concepts/storage/persistent-volumes/ · https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/

## Task
1. Create PV `pv-data`: 1Gi, `ReadWriteOnce`, reclaim `Retain`, storageClassName `manual`, hostPath `/mnt/cka-s01/data`.
2. Create PV `pv-shared`: 2Gi, `ReadWriteMany`, reclaim `Retain`, storageClassName `manual`, hostPath `/mnt/cka-s01/shared`.
3. In namespace `s01`, create PVC `data-claim` (500Mi, RWO, class `manual`). It must bind to **`pv-data`**, not to the existing 600Mi decoy `pv-small`.
4. Create PVC `shared-claim` (1Gi, RWX, class `manual`), and pod `reader` (busybox:1.37, `sleep 3600`) mounting it at `/shared`.
5. Create pod `writer` (busybox:1.37) that writes `hello` to `/data/hello.txt` on `data-claim` and then sleeps.
6. Delete pod `writer` and PVC `data-claim`. Write the phase of `pv-data` at that moment to `~/cka-answers/s01-phase.txt`.
7. Make `pv-data` **Available** again **without deleting it**.
