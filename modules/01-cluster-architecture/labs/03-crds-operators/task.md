# Lab 01-03 · CRDs and operators (15 min)

**Goal:** install an operator with Helm, discover its CRDs, and drive it with custom resources.
**Docs:** https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/ · https://kubernetes.io/docs/concepts/extend-kubernetes/operator/ · https://helm.sh/docs/helm/helm_install/

## Task
1. The Helm repo `jetstack` is configured. Install chart `jetstack/cert-manager` version **v1.21.3** as release `cert-manager` in namespace `cert-manager` (create it), with the chart value `crds.enabled=true`.
2. Write the names of all CRDs in the API group `cert-manager.io`, one per line, to `~/cka-answers/c03-crds.txt`.
3. Create a **ClusterIssuer** `selfsigned` that uses the `selfSigned` issuer type.
4. In namespace `c03`, create a **Certificate** `web-cert` issued by ClusterIssuer `selfsigned`, with `secretName: web-tls` and DNS name `web.c03.svc`. The operator must create Secret `web-tls`.
5. A custom CRD `backups.ops.cka.io` is installed. In `c03`, create a `Backup` named `nightly` with `schedule: "0 2 * * *"`, `retention: 7` and `target: etcd`.
