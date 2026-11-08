# Lab 01-04 · Helm: install and manage a release (15 min)

**Goal:** go through the full Helm release lifecycle: repo → install with values → upgrade → history → rollback → template.
**Docs:** https://helm.sh/docs/intro/using_helm/ · https://helm.sh/docs/helm/helm_rollback/

## Task (namespace `c04`)
1. Add the Helm repo `podinfo` with URL `https://stefanprodan.github.io/podinfo`.
2. Install chart `podinfo/podinfo` **version 6.16.0** as release `web` in `c04`, with `replicaCount=2` and `ui.message=hello-cka`.
3. Upgrade the release to chart version **6.17.0**, keeping your values and setting `replicaCount=3`.
4. Roll back to the **first** revision.
5. Write the release's current revision number to `~/cka-answers/c04-revision.txt`.
6. Render chart version 6.17.0 with `replicaCount=4` to `~/cka-answers/c04-manifests.yaml` **without installing anything**.
