# Solution 04-02

```yaml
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
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: auto-claim, namespace: s02}
spec: {accessModes: [ReadWriteOnce], resources: {requests: {storage: 256Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: app, namespace: s02}
spec:
  containers: [{name: c, image: busybox:1.37, command: [sleep, "3600"], volumeMounts: [{name: d, mountPath: /data}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: auto-claim}}]
```
```bash
for sc in $(k get sc -o name | grep -v '/fast$'); do
  k patch $sc -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
done
k apply -f s02.yaml        # create the SC first, then the PVC
k get sc ; k -n s02 get pvc auto-claim      # Bound, STORAGECLASS fast
k -n s02 get pvc auto-claim -o jsonpath='{.spec.volumeName}' > ~/cka-answers/s02-pv.txt
```

Order matters: the default class is written into the PVC **when it's created**. A PVC created before `fast` became the default keeps the old class, or none at all.
