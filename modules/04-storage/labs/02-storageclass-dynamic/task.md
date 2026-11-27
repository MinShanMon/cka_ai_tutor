# Lab 04-02 · StorageClass and dynamic provisioning (15 min)

**Goal:** define a StorageClass, make it the default, and let PVCs create PVs on demand.
**Docs:** https://kubernetes.io/docs/concepts/storage/storage-classes/ · https://kubernetes.io/docs/tasks/administer-cluster/change-default-storage-class/

## Task
1. Create StorageClass `fast`:
   - provisioner `rancher.io/local-path`
   - `reclaimPolicy: Delete`
   - `volumeBindingMode: WaitForFirstConsumer`
   - `allowVolumeExpansion: true`
2. Make `fast` the **only** default StorageClass in the cluster.
3. In `s02`, create PVC `auto-claim` (256Mi, RWO) **without** a `storageClassName`. It must get `fast`.
4. In `s02`, create pod `app` (busybox:1.37, `sleep 3600`) mounting PVC `auto-claim` at `/data`. The PVC must become Bound.
5. Write the name of the PV that was created automatically to `~/cka-answers/s02-pv.txt`.
