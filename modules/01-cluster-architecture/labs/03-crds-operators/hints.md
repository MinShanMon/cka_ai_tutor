## Hint 1
- `helm search repo jetstack/cert-manager --versions | head`, then `helm install ... --version v1.21.3 -n cert-manager --create-namespace --set crds.enabled=true`.
- When it's done: `kubectl -n cert-manager get pods`. Wait until all are Running before you create Issuers.

## Hint 2
- `kubectl get crd | grep cert-manager.io` also matches `acme.cert-manager.io`. Filter on the group exactly: `kubectl get crd -o jsonpath='{range .items[?(@.spec.group=="cert-manager.io")]}{.metadata.name}{"\n"}{end}'`.
- `kubectl explain certificate.spec` and `kubectl explain clusterissuer.spec.selfSigned` show the fields. `kubectl explain backup.spec` works for the custom CRD.

## Hint 3
```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata: {name: selfsigned}
spec: {selfSigned: {}}
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata: {name: web-cert, namespace: c03}
spec:
  secretName: web-tls
  dnsNames: [web.c03.svc]
  issuerRef: {name: selfsigned, kind: ClusterIssuer}
---
apiVersion: ops.cka.io/v1alpha1
kind: Backup
metadata: {name: nightly, namespace: c03}
spec: {schedule: "0 2 * * *", retention: 7, target: etcd}
```
