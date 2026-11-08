# Solution 05-01

```bash
k -n t01 get pods                         # all Pending
k -n t01 describe pod -l app=api   | sed -n '/Events/,$p'   # Insufficient cpu
k -n t01 describe pod -l app=web   | sed -n '/Events/,$p'   # didn't match node selector
k -n t01 describe pod -l app=cache | sed -n '/Events/,$p'   # unbound PVC
```

1. **api:** `cpu: "100"` asks for 100 cores.
   ```bash
   k -n t01 set resources deploy api --requests=cpu=100m,memory=64Mi
   ```
2. **web:** the nodeSelector wants `disktype=ssd`.
   ```bash
   k get nodes                               # pick a worker
   k label node <worker> disktype=ssd
   ```
3. **cache:** StorageClass `fast-ssd` doesn't exist, and `storageClassName` can't be changed on an existing PVC.
   ```bash
   k get sc                                  # local-path exists
   k -n t01 get pvc cache-data -o yaml > pvc.yaml
   # edit: storageClassName: local-path ; delete status, uid, resourceVersion, annotations
   k -n t01 delete pvc cache-data
   k -n t01 apply -f pvc.yaml
   ```
   local-path uses `WaitForFirstConsumer`, so the PVC binds as soon as the pending pod is scheduled.

```bash
k -n t01 get deploy,pvc
```
