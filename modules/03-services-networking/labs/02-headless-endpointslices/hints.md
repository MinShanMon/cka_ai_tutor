## Hint 1
- Headless means `clusterIP: None`. `kubectl create service clusterip db --clusterip=None --tcp=80:80` gets you close. Check that the selector is `app=db`.
- `kubectl get endpointslices -n n02 -l kubernetes.io/service-name=web -o yaml` shows `conditions.ready` for each endpoint.

## Hint 2
An EndpointSlice for a selector-less Service needs:
- the label `kubernetes.io/service-name: legacy`
- `addressType: IPv4`
- `ports` whose `name` matches the Service port name. Use `""` if the port is unnamed, or leave the name out on both.
- `endpoints: [{addresses: [<ip>]}]`

## Hint 3
```yaml
apiVersion: v1
kind: Service
metadata: {name: legacy, namespace: n02}
spec: {ports: [{port: 80, targetPort: 80}]}
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: legacy-1
  namespace: n02
  labels: {kubernetes.io/service-name: legacy}
addressType: IPv4
ports: [{port: 80, protocol: TCP}]
endpoints: [{addresses: ["<legacy-backend IP>"]}]
```
