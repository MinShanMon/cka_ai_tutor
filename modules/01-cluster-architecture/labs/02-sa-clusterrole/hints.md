## Hint 1
- `kubectl create sa`, `kubectl create clusterrole` and `kubectl create clusterrolebinding --serviceaccount=<ns>:<name>`.
- To change a Deployment's ServiceAccount: `kubectl set serviceaccount`.

## Hint 2
- `automountServiceAccountToken: false` is a top-level field of the ServiceAccount object. `kubectl edit sa auditor -n c02` or `kubectl patch` sets it.
- A RoleBinding can reference a ClusterRole. The permissions then apply in the RoleBinding's namespace only.

## Hint 3
```bash
k -n c02 create sa monitor
k create clusterrole node-viewer --verb=get,list,watch --resource=nodes
k create clusterrolebinding monitor-node-viewer --clusterrole=node-viewer --serviceaccount=c02:monitor
k -n c02 set serviceaccount deploy monitor monitor
k -n c02 create sa auditor
k -n c02 patch sa auditor -p '{"automountServiceAccountToken":false}'
k -n c02-apps create rolebinding auditor-view --clusterrole=view --serviceaccount=c02:auditor
k auth can-i list pods -n default --as=system:serviceaccount:c02:auditor > ~/cka-answers/c02-auditor-default.txt
```
