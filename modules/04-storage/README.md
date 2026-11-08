# 04 · Storage (10%)

| Competency | Labs |
|---|---|
| Storage classes and dynamic provisioning | 02 |
| Volume types, access modes and reclaim policies | 01 (PV/PVC, Retain → Released → Available) · 03 (emptyDir, projected) |
| Manage PVs and PVCs | 01 · 02 · 03 (expansion) |

## Binding, in one picture

```mermaid
flowchart LR
  PVC[PVC<br/>size, accessModes,<br/>storageClassName] -->|static: matching PV exists| PV[(PV)]
  PVC -->|dynamic: StorageClass| SC[StorageClass<br/>provisioner, reclaimPolicy,<br/>volumeBindingMode,<br/>allowVolumeExpansion] -->|provisioner creates| PV
  POD[Pod] -->|volumes: persistentVolumeClaim| PVC
```

A PVC binds to a PV when all of these hold:
- the same `storageClassName`; `""` means "no class, static only"
- the access modes are a subset of the PV's
- the PV capacity is ≥ the request
- the selector, if any, matches

`WaitForFirstConsumer` delays binding until a pod uses the PVC, so the volume is created on the pod's node. That's how local-path works.

| Access mode | Short | Meaning |
|---|---|---|
| ReadWriteOnce | RWO | Read-write by **one node** (several pods on that node may share it) |
| ReadOnlyMany | ROX | Read-only by many nodes |
| ReadWriteMany | RWX | Read-write by many nodes (NFS, CephFS, ...) |
| ReadWriteOncePod | RWOP | Read-write by **one pod** |

| Reclaim policy | What happens when the PVC is deleted |
|---|---|
| Retain | The PV becomes `Released` and its data is kept. An admin cleans it up, or removes `spec.claimRef` to reuse it |
| Delete | The PV and the backing storage are deleted. This is the default for dynamic provisioning |
| Recycle | Deprecated. Don't use it |

## Docs (allowed in the exam)

- Persistent Volumes: https://kubernetes.io/docs/concepts/storage/persistent-volumes/
- Storage Classes: https://kubernetes.io/docs/concepts/storage/storage-classes/ · default class: https://kubernetes.io/docs/tasks/administer-cluster/change-default-storage-class/
- Dynamic provisioning: https://kubernetes.io/docs/concepts/storage/dynamic-provisioning/
- Volumes (emptyDir, hostPath, projected, ...): https://kubernetes.io/docs/concepts/storage/volumes/ · projected: https://kubernetes.io/docs/concepts/storage/projected-volumes/
- Configure a Pod to use a PV: https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/
- Expanding PVCs: https://kubernetes.io/docs/concepts/storage/persistent-volumes/#expanding-persistent-volumes-claims
