## Hint 1
Run `kubectl create role -h` and `kubectl create rolebinding -h`. Both have `--verb`, `--resource`, `--user`, `--group` and `--serviceaccount`. A subresource is written as `resource/subresource`.

## Hint 2
- An API group goes in the resource name: `--resource=deployments.apps`.
- `kubectl get csr` shows the condition. `kubectl certificate approve <name>` approves it.
- The certificate is in `.status.certificate`, base64-encoded.

## Hint 3
```bash
k -n c01 create role pod-reader --verb=get,list,watch --resource=pods,pods/log
k -n c01 create rolebinding pod-reader-jane --role=pod-reader --user=jane
k -n c01 create role deploy-manager --verb=get,list,create,update,patch,delete --resource=deployments.apps
k -n c01 edit role deploy-manager     # add a rule: apps / deployments/scale / update,patch
k -n c01 create rolebinding devs-deploy --role=deploy-manager --group=devs
k certificate approve jane
k get csr jane -o jsonpath='{.status.certificate}' | base64 --decode > ~/cka-answers/c01-jane.crt
k auth can-i delete pods -n c01 --as jane > ~/cka-answers/c01-canidelete.txt
```
