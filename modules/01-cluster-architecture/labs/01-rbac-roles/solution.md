# Solution 01-01

```bash
k -n c01 create role pod-reader --verb=get,list,watch --resource=pods,pods/log
k -n c01 create rolebinding pod-reader-jane --role=pod-reader --user=jane
k -n c01 create role deploy-manager --verb=get,list,create,update,patch,delete --resource=deployments.apps $do > dm.yaml
```
Add the scale rule to `dm.yaml`, then apply it:
```yaml
- apiGroups: ["apps"]
  resources: ["deployments/scale"]
  verbs: ["update","patch"]
```
```bash
k apply -f dm.yaml
k -n c01 create rolebinding devs-deploy --role=deploy-manager --group=devs

k get csr                                   # jane Pending
k certificate approve jane
k get csr jane -o jsonpath='{.status.certificate}' | base64 --decode > ~/cka-answers/c01-jane.crt
openssl x509 -in ~/cka-answers/c01-jane.crt -noout -subject     # CN=jane, O=devs

k auth can-i delete pods -n c01 --as jane > ~/cka-answers/c01-canidelete.txt    # no
k auth can-i create deploy -n c01 --as jane --as-group devs                      # yes
```

Optional: use the certificate as jane.
```bash
k config set-credentials jane --client-key=$HOME/cka-labs/c01/jane.key --client-certificate=$HOME/cka-answers/c01-jane.crt --embed-certs
k config set-context jane --cluster="$(k config view --minify -o jsonpath='{.clusters[0].name}')" --user=jane --namespace=c01
k --context jane get pods ; k --context jane delete deploy web --dry-run=server
```
