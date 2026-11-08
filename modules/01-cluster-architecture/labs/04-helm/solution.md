# Solution 01-04

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update
helm search repo podinfo/podinfo --versions | head -5
helm install web podinfo/podinfo -n c04 --version 6.16.0 --set replicaCount=2 --set ui.message=hello-cka
helm upgrade web podinfo/podinfo -n c04 --version 6.17.0 --reuse-values --set replicaCount=3
helm history web -n c04
helm rollback web 1 -n c04
helm history web -n c04                         # 3  rolled back ... "Rollback to 1"
helm status web -n c04 -o json | grep -o '"version":[0-9]*' | head -1   # or read it from history
echo 3 > ~/cka-answers/c04-revision.txt
helm template web podinfo/podinfo --version 6.17.0 --set replicaCount=4 > ~/cka-answers/c04-manifests.yaml
helm get values web -n c04                      # replicaCount 2, ui.message hello-cka
```

Commands worth knowing:
- `helm show values podinfo/podinfo` lists every value you can set.
- `helm get manifest web -n c04` shows what Helm actually applied.
- `helm list -A` lists releases in all namespaces.
