# Lab 01-05 · Kustomize: bases and overlays (12 min)

**Goal:** customise one base for an environment without copying YAML.
**Docs:** https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/

## Task
A base is in `~/cka-labs/c05/base`. Finish the overlay `~/cka-labs/c05/overlays/prod/kustomization.yaml` so that it:

1. Puts everything in namespace `c05-prod`. Create the namespace yourself or from the overlay.
2. Adds the name prefix `prod-`.
3. Adds the label `env: prod` to all resources **and** selectors.
4. Runs **3** replicas of Deployment `web`.
5. Uses image `nginx:1.31-alpine` for container `nginx` of Deployment `web`.
6. Overrides the generated ConfigMap `app-config` so that `MODE=prod`.

Then apply it with `kubectl apply -k`. Don't edit any file in `base/`.
