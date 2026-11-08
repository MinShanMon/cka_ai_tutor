## Hint 1
- Pod IPs: `kubectl -n n01 get pods -o wide`.
- `kubectl expose` creates ClusterIP, NodePort and LoadBalancer Services from the Deployment's selector.
- `kubectl create service externalname` creates the CNAME Service.

## Hint 2
`kubectl expose` can't set a fixed nodePort. Generate YAML with `$do`, add `nodePort: 30180` under `ports`, and apply it. Or `kubectl patch` the Service afterwards.

## Hint 3
```bash
k -n n01 expose deploy web --name=web-clusterip --port=80 --target-port=8080
k -n n01 expose deploy web --name=web-nodeport --type=NodePort --port=80 --target-port=8080
k -n n01 patch svc web-nodeport --type=json -p='[{"op":"replace","path":"/spec/ports/0/nodePort","value":30180}]'
k -n n01 expose deploy web --name=web-lb --type=LoadBalancer --port=8080 --target-port=8080
k -n n01 get svc web-lb -o jsonpath='{.spec.ports[0].nodePort}' > ~/cka-answers/n01-lb-nodeport.txt
k -n n01 create service externalname docs --external-name=kubernetes.io
```
