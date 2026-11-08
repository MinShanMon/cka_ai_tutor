# Solution 04-01

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: pv-data}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /mnt/cka-s01/data, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolume
metadata: {name: pv-shared}
spec:
  capacity: {storage: 2Gi}
  accessModes: [ReadWriteMany]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /mnt/cka-s01/shared, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: data-claim, namespace: s01}
spec: {storageClassName: manual, volumeName: pv-data, accessModes: [ReadWriteOnce], resources: {requests: {storage: 500Mi}}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: shared-claim, namespace: s01}
spec: {storageClassName: manual, accessModes: [ReadWriteMany], resources: {requests: {storage: 1Gi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: reader, namespace: s01}
spec:
  containers: [{name: c, image: busybox:1.37, command: [sleep, "3600"], volumeMounts: [{name: v, mountPath: /shared}]}]
  volumes: [{name: v, persistentVolumeClaim: {claimName: shared-claim}}]
---
apiVersion: v1
kind: Pod
metadata: {name: writer, namespace: s01}
spec:
  containers: [{name: c, image: busybox:1.37, command: ["sh","-c","echo hello > /data/hello.txt; sleep 3600"], volumeMounts: [{name: v, mountPath: /data}]}]
  volumes: [{name: v, persistentVolumeClaim: {claimName: data-claim}}]
```
```bash
k apply -f s01.yaml ; k get pv,pvc -A
k -n s01 delete pod writer ; k -n s01 delete pvc data-claim
k get pv pv-data -o jsonpath='{.status.phase}' > ~/cka-answers/s01-phase.txt   # Released
k patch pv pv-data -p '{"spec":{"claimRef":null}}'                             # -> Available
```

`volumeName` pins the claim. Without it the 600Mi decoy wins as the smallest fit.

`hello.txt` is still in `/mnt/cka-s01/data` on that node, because `Retain` never deletes data. A new claim that binds this PV sees the old file. Clean it up first in real life.
