# Storage cheatsheet

```bash
k get pv,pvc -A ; k get sc
k describe pvc P                       # Events: waiting for first consumer / no PV matches
k patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
k patch pv PV -p '{"spec":{"claimRef":null}}'          # Released -> Available (Retain)
k patch pv PV -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
k patch pvc P -p '{"spec":{"resources":{"requests":{"storage":"2Gi"}}}}'   # expand (SC allowVolumeExpansion)
```

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: pv-data}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /mnt/data, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: data-claim}
spec:
  storageClassName: manual
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 500Mi}}
---
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
  annotations: {storageclass.kubernetes.io/is-default-class: "true"}
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
# pod volumes
volumes:
- {name: cache, emptyDir: {medium: Memory, sizeLimit: 64Mi}}
- name: bundle
  projected:
    sources:
    - configMap: {name: cfg}
    - secret: {name: sec}
    - downwardAPI: {items: [{path: labels, fieldRef: {fieldPath: metadata.labels}}]}
- {name: data, persistentVolumeClaim: {claimName: data-claim}}
```
