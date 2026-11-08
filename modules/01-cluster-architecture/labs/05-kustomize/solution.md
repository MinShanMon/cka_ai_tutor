# Solution 01-05

```bash
cd ~/cka-labs/c05/overlays/prod
cat > namespace.yaml <<'Y'
apiVersion: v1
kind: Namespace
metadata: {name: c05-prod}
Y
cat > kustomization.yaml <<'Y'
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
Y
k kustomize .                     # review
k apply -k .
k -n c05-prod get deploy,svc,cm --show-labels
```

Notes:
- Generated ConfigMaps get a hash suffix (`prod-app-config-<hash>`). Kustomize rewrites the `configMapRef` in the Deployment to match, so changing `MODE` rolls the pods.
- `namePrefix` isn't added to the Namespace object itself.
