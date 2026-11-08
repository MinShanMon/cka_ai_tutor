# Lab 01-02 · ServiceAccounts, ClusterRoles, auth can-i (15 min)

**Goal:** give workloads an identity, and scope permissions cluster-wide vs per namespace.
**Docs:** https://kubernetes.io/docs/reference/access-authn-authz/rbac/#default-roles-and-role-bindings · https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/

## Task
1. Create ServiceAccount `monitor` in namespace `c02`.
2. Create ClusterRole `node-viewer` (`get`, `list`, `watch` on `nodes`). Bind it to `c02:monitor` with ClusterRoleBinding `monitor-node-viewer`.
3. Make Deployment `c02/monitor` run as ServiceAccount `monitor`.
4. Create ServiceAccount `auditor` in `c02`, with **automatic token mounting disabled** on the ServiceAccount.
5. Give `c02:auditor` **read-only** access to namespace `c02-apps` **only**. Reuse the built-in ClusterRole `view` through a RoleBinding named `auditor-view`.
6. Write the output of `kubectl auth can-i list pods -n default --as=system:serviceaccount:c02:auditor` to `~/cka-answers/c02-auditor-default.txt`.
