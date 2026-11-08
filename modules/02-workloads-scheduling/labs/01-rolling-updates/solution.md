# Solution 02-01

```bash
k -n w01 patch deploy web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
k -n w01 set image deploy/web nginx=nginx:1.31-alpine
k -n w01 annotate deploy/web kubernetes.io/change-cause="upgrade to 1.31" --overwrite
k -n w01 rollout status deploy/web
k -n w01 set image deploy/web nginx=nginx:9.99-broken
k -n w01 rollout status deploy/web --timeout=20s      # stuck: 1 new pod ImagePullBackOff, 4 old still Ready
k -n w01 rollout history deploy/web
k -n w01 rollout undo deploy/web                       # or --to-revision=2
k -n w01 scale deploy web --replicas=5
k -n w01 rollout history deploy/web | tail -2          # e.g. "4  upgrade to 1.31"
k -n w01 rollout history deploy/web | awk 'NF{r=$1} END{print r}' > ~/cka-answers/w01-revision.txt
```

How revisions work:
- A rollback **renumbers**: the old revision 2 becomes revision 4. Revision 2 then disappears from the history.
- Scaling doesn't create a revision. Only changes to the pod template do.
- With `maxUnavailable: 0` the broken release can never take away capacity.
