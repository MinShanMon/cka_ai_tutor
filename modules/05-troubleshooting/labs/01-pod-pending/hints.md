## Hint 1
Start every Pending investigation with `kubectl -n t01 describe pod <pod>` and read the **Events** at the bottom. The FailedScheduling message gives one reason for each node.

## Hint 2
- `api`: "Insufficient cpu". Look at the CPU request: `"100"` means one hundred *cores*.
- `web`: "didn't match Pod's node affinity/selector". Run `kubectl get deploy web -o jsonpath='{.spec.template.spec.nodeSelector}'`.
- `cache`: "unbound immediate PersistentVolumeClaims". Run `kubectl get pvc,sc`. Does StorageClass `fast-ssd` exist?

## Hint 3
- `kubectl -n t01 set resources deploy api --requests=cpu=100m,memory=64Mi`
- `kubectl label node <worker> disktype=ssd`
- PVC `storageClassName` is immutable. Export the PVC (`kubectl get pvc cache-data -o yaml`), delete it, and re-create it with `storageClassName: local-path`, or with the default class.
