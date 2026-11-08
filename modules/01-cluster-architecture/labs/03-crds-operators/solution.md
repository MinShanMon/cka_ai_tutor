# Solution 01-03

```bash
helm search repo jetstack/cert-manager --versions | head -3
helm install cert-manager jetstack/cert-manager --version v1.21.3 \
  -n cert-manager --create-namespace --set crds.enabled=true --wait
k -n cert-manager get pods
k get crd -o jsonpath='{range .items[?(@.spec.group=="cert-manager.io")]}{.metadata.name}{"\n"}{end}' > ~/cka-answers/c03-crds.txt
k api-resources --api-group=cert-manager.io          # another way to explore
```

Apply the three objects from Hint 3, then check them:
```bash
k -n c03 get certificate web-cert                    # READY True
k -n c03 get secret web-tls                          # kubernetes.io/tls
k -n c03 get backup nightly -o yaml                  # the shortname "bk" works too
```

How the operator pattern works here:
- CRDs extend the API with new kinds.
- The cert-manager **controller** watches Certificates and reconciles them into Secrets.
- The `Backup` CRD has **no controller**. Kubernetes stores and validates the objects, but nothing acts on them.
- Schema validation still applies: try `retention: 0` and the API server rejects it (minimum 1).
