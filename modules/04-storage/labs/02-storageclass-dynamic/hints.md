## Hint 1
Copy a StorageClass example from the docs and change the fields. Default status is the annotation `storageclass.kubernetes.io/is-default-class`. Run `kubectl get sc` and look for `(default)`.

## Hint 2
- Set the annotation to `"false"` on every other StorageClass.
- A PVC created **without** `storageClassName` gets the default class written into it by the admission controller.
- The PVC stays Pending until the pod exists, because of `WaitForFirstConsumer`.

## Hint 3
```bash
k patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
k get pvc -n s02 auto-claim -o jsonpath='{.spec.volumeName}' > ~/cka-answers/s02-pv.txt
```
