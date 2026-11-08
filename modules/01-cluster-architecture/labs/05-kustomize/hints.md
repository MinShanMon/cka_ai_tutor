## Hint 1
Run `kubectl kustomize ~/cka-labs/c05/overlays/prod` to see the rendered output before you apply. The useful kustomization fields here are `namespace`, `namePrefix`, `labels`, `replicas`, `images` and `configMapGenerator` (with `behavior`).

## Hint 2
- `labels: [{pairs: {env: prod}, includeSelectors: true}]`. The old `commonLabels` field is deprecated.
- `replicas: [{name: web, count: 3}]`. Use the name **before** the prefix is added.
- `images: [{name: <image name without tag>, newTag: ...}]`. The base image is `nginx:1.30-alpine`, so its name is `nginx`.
- `configMapGenerator: [{name: app-config, behavior: merge, literals: [MODE=prod]}]`.

## Hint 3
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources: [../../base, namespace.yaml]
namespace: c05-prod
namePrefix: prod-
labels:
- pairs: {env: prod}
  includeSelectors: true
replicas:
- {name: web, count: 3}
images:
- {name: nginx, newTag: 1.31-alpine}
configMapGenerator:
- {name: app-config, behavior: merge, literals: [MODE=prod]}
```
`namespace.yaml` is a plain Namespace `c05-prod`. You can also just run `kubectl create ns c05-prod` first.
