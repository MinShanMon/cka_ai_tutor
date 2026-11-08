# Solution 01-02

```bash
k -n c02 create sa monitor
k create clusterrole node-viewer --verb=get,list,watch --resource=nodes
k create clusterrolebinding monitor-node-viewer --clusterrole=node-viewer --serviceaccount=c02:monitor
k -n c02 set serviceaccount deploy monitor monitor
k -n c02 create sa auditor
k -n c02 patch sa auditor -p '{"automountServiceAccountToken":false}'
k -n c02-apps create rolebinding auditor-view --clusterrole=view --serviceaccount=c02:auditor
k auth can-i list pods -n default --as=system:serviceaccount:c02:auditor > ~/cka-answers/c02-auditor-default.txt   # no
```

Check:
```bash
k auth can-i list nodes --as=system:serviceaccount:c02:monitor           # yes
k auth can-i list pods -n c02-apps --as=system:serviceaccount:c02:auditor   # yes
k auth can-i delete pods -n c02-apps --as=system:serviceaccount:c02:auditor # no (view is read-only)
k -n c02 get pod -l app=monitor -o jsonpath='{.items[0].spec.serviceAccountName}'
```

- **ClusterRole + ClusterRoleBinding** grants the rules in every namespace, plus access to cluster-scoped resources such as nodes.
- **ClusterRole + RoleBinding** grants the rules in one namespace.
- The built-in roles `view`, `edit`, `admin` and `cluster-admin` exist in every cluster.
