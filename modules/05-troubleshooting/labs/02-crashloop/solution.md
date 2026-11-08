# Solution 05-02

```bash
k -n t02 get pods -w                                   # watch RESTARTS climb
k -n t02 describe pod -l app=web | grep -A3 -E 'Last State|Liveness'
k -n t02 logs -l app=reader --previous                 # cat: can't open '/config/app.conf'
k -n t02 get pod -l app=cache -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.reason}'   # OOMKilled
```

| Deployment | Root cause | Fix |
|---|---|---|
| web | Liveness probe checks port 8080; nginx listens on 80 | `k -n t02 patch deploy web --type=json -p='[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]'` |
| reader | ConfigMap key is `app.cfg`, but the file must be `app.conf` | Rename the key in the ConfigMap (`k edit cm reader-config`), then `k rollout restart deploy reader` |
| cache | Memory limit 20Mi < usage → `OOMKilled` (exit 137) | `k -n t02 set resources deploy cache --limits=memory=128Mi` |

```bash
echo OOMKilled > ~/cka-answers/t02-cache-reason.txt
```

The ConfigMap fix: a mounted ConfigMap updates in the pod after about a minute, but a container that has already crashed only picks it up when it restarts. `rollout restart` makes that happen now.
