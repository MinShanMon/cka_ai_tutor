# Solution 05-08

There are three faults:

| Policy | Bug | Fix |
|---|---|---|
| `allow-dns` | `namespaceSelector: {name: kube-system}`. That label doesn't exist. | Use `kubernetes.io/metadata.name: kube-system`, which every namespace gets automatically |
| `backend-ingress` | `from: app=front-end` | `app=frontend` |
| `db-ingress` | `port: 6380` | `port: 6379` |

```bash
k -n t08 patch netpol allow-dns --type=json -p='[{"op":"replace","path":"/spec/egress/0/to/0/namespaceSelector/matchLabels","value":{"kubernetes.io/metadata.name":"kube-system"}}]'
k -n t08 patch netpol backend-ingress --type=json -p='[{"op":"replace","path":"/spec/ingress/0/from/0/podSelector/matchLabels","value":{"app":"frontend"}}]'
k -n t08 patch netpol db-ingress --type=json -p='[{"op":"replace","path":"/spec/ingress/0/ports/0/port","value":6379}]'
```

frontend → db stays blocked. Nothing gives the frontend egress to the db, and `db-ingress` only allows traffic from the backend.

```mermaid
flowchart LR
  F[frontend] -- "egress ok + ingress ok :8080" --> B[backend]
  B -- "egress ok + ingress ok :6379" --> D[db]
  F -. "no egress rule" .-x D
  F & B & D -- "UDP/TCP 53" --> DNS[(kube-dns)]
```
