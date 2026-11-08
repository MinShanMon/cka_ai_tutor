## Hint 1
There's no `kubectl create pv`. Copy the PV and PVC examples from the docs page "Configure a Pod to Use a PersistentVolume". Check the result with `kubectl get pv,pvc -A`.

## Hint 2
- Both `pv-small` (600Mi) and `pv-data` (1Gi) satisfy a 500Mi RWO claim of class `manual`. The binder picks the **smallest** match, so `pv-small` would win.
- To pin a claim to one PV, set `spec.volumeName: pv-data` on the PVC. A label `selector` also works.
- After the PVC is deleted, a `Retain` PV goes to `Released`. It still has `spec.claimRef` pointing to the deleted claim.

## Hint 3
```bash
k -n s01 delete pod writer ; k -n s01 delete pvc data-claim
k get pv pv-data -o jsonpath='{.status.phase}' > ~/cka-answers/s01-phase.txt     # Released
k patch pv pv-data -p '{"spec":{"claimRef":null}}'
k get pv pv-data                                                                  # Available
```
