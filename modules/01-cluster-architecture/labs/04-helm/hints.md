## Hint 1
`helm repo add`, `helm search repo podinfo --versions`, `helm install <release> <repo>/<chart> -n <ns> --version <v> --set k=v`.

## Hint 2
- `helm upgrade` resets values to the chart defaults unless you pass `--reuse-values` or set the values again.
- `helm history web -n c04` lists the revisions. A rollback adds a **new** revision.

## Hint 3
```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo && helm repo update
helm install web podinfo/podinfo -n c04 --version 6.16.0 --set replicaCount=2 --set ui.message=hello-cka
helm upgrade web podinfo/podinfo -n c04 --version 6.17.0 --reuse-values --set replicaCount=3
helm rollback web 1 -n c04
helm history web -n c04          # last line = current revision (3)
helm template web podinfo/podinfo --version 6.17.0 --set replicaCount=4 > ~/cka-answers/c04-manifests.yaml
```
