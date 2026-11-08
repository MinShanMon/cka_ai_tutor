## Hint 1
Test DNS by itself first: `kubectl -n t08 exec deploy/frontend -- /agnhost connect kubernetes.default:443 --timeout=3s`. If it fails with a lookup error, the problem is DNS egress, before you even get to the app ports.
Then list the policies with `kubectl -n t08 get netpol` and read each one with `kubectl -n t08 describe netpol <name>`.

## Hint 2
A connection needs **egress allowed on the source AND ingress allowed on the destination**. Check each hop:
- `allow-dns`: which label does the namespaceSelector use? Run `kubectl get ns kube-system --show-labels`.
- `backend-ingress`: does `app: front-end` match the frontend pods? Run `kubectl -n t08 get pods --show-labels`.
- `db-ingress`: which port does the db listen on?

## Hint 3
```bash
k -n t08 edit netpol allow-dns         # matchLabels: {kubernetes.io/metadata.name: kube-system}
k -n t08 edit netpol backend-ingress   # from podSelector app: frontend
k -n t08 edit netpol db-ingress        # port: 6379
```
