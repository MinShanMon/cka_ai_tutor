## Hint 1
`kubectl -n w01 edit deploy web` and change `spec.strategy.rollingUpdate`, or use `kubectl patch`. To change the image, use `kubectl set image deploy/web <container>=<image>`. The container name is `nginx`.

## Hint 2
- **Change cause:** annotate the Deployment with `kubernetes.io/change-cause` **after** `set image`, in the same rollout. It's copied to the new ReplicaSet.
- `kubectl rollout status deploy/web --timeout=20s` shows it stuck. `kubectl rollout history deploy/web` lists the revisions.

## Hint 3
```bash
k -n w01 patch deploy web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
k -n w01 set image deploy/web nginx=nginx:1.31-alpine
k -n w01 annotate deploy/web kubernetes.io/change-cause="upgrade to 1.31" --overwrite
k -n w01 set image deploy/web nginx=nginx:9.99-broken
k -n w01 rollout undo deploy/web           # back to the previous revision (1.31)
k -n w01 scale deploy web --replicas=5
k -n w01 rollout history deploy/web        # last revision = 1.31
```
