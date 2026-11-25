---
question: "What is a PV (PersistentVolume), and how does it relate to a PVC and a StorageClass?"
domain: storage
tags: pv, persistentvolume, pvc, persistentvolumeclaim, storageclass, accessModes, reclaimPolicy, binding, hostPath
k8s: "1.37"
source: model + checked with k explain, api-resources and --dry-run=server on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/storage/persistent-volumes/ , https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/
created: 2026-11-25
updated: 2026-11-25
last_asked: 2026-11-25
times_asked: 1
---

# What is a PV (PersistentVolume), and how does it relate to a PVC and a StorageClass?

## Answer
A **PersistentVolume (PV)** is a piece of storage registered in the cluster: a disk, an NFS share or a node directory, with a size and access modes. It is a **cluster-scoped** object, so it has no namespace. It outlives every pod.
A **PersistentVolumeClaim (PVC)** is a **namespaced** request for storage ("1Gi, ReadWriteOnce, class X"). Kubernetes **binds** the PVC to one PV that fits. A pod then uses the PVC as a volume (`persistentVolumeClaim.claimName`), never the PV directly.
A **StorageClass** creates PVs on demand (dynamic provisioning), so nobody has to pre-create them.

Analogy: the PV is a parking space, the PVC is a parking ticket, the pod is the car. The car shows its ticket, never the space number.

```
Pod ──volumes.persistentVolumeClaim.claimName──► PVC (namespaced) ──bound 1:1──► PV (cluster-wide) ──► real storage
                                                    │
                                     no matching PV? └─► StorageClass provisions a new PV
```

| PV field | Meaning |
|---|---|
| `capacity.storage` | size, e.g. `1Gi` |
| `accessModes` | `ReadWriteOnce` (RWO: one node), `ReadOnlyMany` (ROX), `ReadWriteMany` (RWX), `ReadWriteOncePod` (RWOP: one pod) |
| `persistentVolumeReclaimPolicy` | what happens after the PVC is deleted: `Retain` (keep data, PV goes `Released`), `Delete` (remove PV and storage), `Recycle` (deprecated) |
| `storageClassName` | must match the PVC's for them to bind |
| `hostPath` / `nfs` / `local` / `csi` | where the data really lives |

Binding needs all of: same `storageClassName`, PV access modes include the requested one, and PV capacity ≥ the request. A 500Mi request can bind a 1Gi PV, and then gets the whole 1Gi.

PV lifecycle (`k get pv` STATUS): `Available` → `Bound` → `Released` (claim deleted, Retain) → manual cleanup. `Failed` if reclaim failed.

## How to find it in the exam
There is no `k create pv` or `k create pvc`. Copy YAML from the docs, or write it with explain:
1. `k api-resources | grep -i persistentvolume` shows the short names `pv`/`pvc` and the NAMESPACED column (`false` for pv, `true` for pvc).
2. `k explain pv.spec | grep -E '^  (accessModes|capacity|hostPath|persistentVolumeReclaimPolicy|storageClassName)\b'` lists the fields you need.
3. `k explain pv.spec.persistentVolumeReclaimPolicy` shows the enum values (Delete, Recycle, Retain).
4. `k explain pvc.spec.resources.requests` shows that a PVC asks for size under `resources.requests.storage`, unlike the PV's `capacity.storage`.
5. Docs page: kubernetes.io → Tasks → Configure Pods and Containers → Configure a Pod to Use a PersistentVolume for Storage. It has a PV, PVC and pod ready to copy.

## Example
```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pv-data             # no namespace: PVs are cluster-wide
spec:
  capacity:
    storage: 1Gi            # PV: capacity.storage
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual  # must match the PVC
  hostPath:
    path: /mnt/data
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pvc            # namespaced: apply with -n
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: manual
  resources:
    requests:
      storage: 500Mi        # PVC: resources.requests.storage
```
The pod side is in [volume-vs-volumemount.md](volume-vs-volumemount.md) (type 5, `persistentVolumeClaim.claimName`).

## Check
```bash
k get pv pv-data                 # STATUS Bound, CLAIM <ns>/data-pvc
k get pvc data-pvc -n <ns>       # STATUS Bound, VOLUME pv-data
k describe pvc data-pvc -n <ns>  # Events say why it is still Pending
```

## Exam traps
- **No `storageClassName` on the PVC means the default class is used.** On the local lab that is `local-path`, which creates a new PV, so the PVC never binds to your hand-made PV. Set the same class on both. Use `storageClassName: ""` to request "no class".
- **`WaitForFirstConsumer`** (the local-path class): the PVC stays `Pending` until a pod uses it. That is normal, not an error.
- PV uses `capacity.storage`, PVC uses `resources.requests.storage`.
- Access modes and class must match exactly. A PVC asking for RWX never binds an RWO-only PV.
- PVs have no namespace. PVCs do: create them in the task's namespace.
- With `Retain`, deleting the PVC leaves the PV `Released`, not `Available`. A new PVC can't bind it until you clear `spec.claimRef` or recreate the PV.

## Related
- [volume-vs-volumemount.md](volume-vs-volumemount.md): how a pod mounts a PVC
- Module 04 Storage: `modules/04-storage/README.md` and its labs

## Also asked as
- What is a PV (PersistentVolume), and how does it relate to a PVC and a StorageClass? (2026-11-25)
- what is PV? (2026-11-25)
