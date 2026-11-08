# Lab 01-01 · RBAC: Roles and RoleBindings (15 min)

**Goal:** grant least-privilege access with imperative commands, then prove it with `kubectl auth can-i`.
**Docs:** https://kubernetes.io/docs/reference/access-authn-authz/rbac/ · https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/

## Task (namespace `c01`)
1. Create Role `pod-reader` allowing `get`, `list`, `watch` on `pods` and `pods/log`.
2. Bind it to **user** `jane` with RoleBinding `pod-reader-jane`.
3. Create Role `deploy-manager` allowing `get`, `list`, `create`, `update`, `patch`, `delete` on `deployments` (group `apps`), plus `update` and `patch` on `deployments/scale`.
4. Bind it to **group** `devs` with RoleBinding `devs-deploy`.
5. CSR `jane` is pending (key and CSR are in `~/cka-labs/c01/`). Approve it and save the issued certificate, PEM-decoded, to `~/cka-answers/c01-jane.crt`.
6. Write the output of `kubectl auth can-i delete pods -n c01 --as jane` to `~/cka-answers/c01-canidelete.txt`.

Jane's certificate has `O=devs`, so with the certificate she gets both Roles.
