## Hint 1
Run `kubectl -n t04 get svc,endpointslices`. An EndpointSlice with no addresses means the selector matches no Ready pods. If there are addresses but the request fails, the ports are wrong.

## Hint 2
Compare these side by side:
```bash
k -n t04 get svc web-svc -o jsonpath='{.spec.selector}{"\n"}{.spec.ports}{"\n"}'
k -n t04 get pods --show-labels
k -n t04 get deploy web api -o jsonpath='{range .items[*]}{.metadata.name}{": "}{.spec.template.spec.containers[0].ports}{"\n"}{end}'
```
A named `targetPort` must match a `containerPort` **name** exactly.

## Hint 3
- `web-svc`: the selector should be `app=web,tier=frontend`, and `targetPort` should be `80` (or `http`).
- `api-svc`: `targetPort` should be `api` (or `8080`).

`kubectl -n t04 edit svc web-svc` is quickest. You can also use `kubectl patch`.
