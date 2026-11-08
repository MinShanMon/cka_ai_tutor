## Hint 1
For each pod, run `kubectl -n t02 describe pod <pod>` and look at:
- **Last State → Reason / Exit Code**
- **Events**, e.g. "Liveness probe failed"

Then `kubectl -n t02 logs <pod> --previous` shows what the dead container printed.

## Hint 2
- `web`: Events say "Liveness probe failed ... :8080 connection refused". Which port does nginx listen on?
- `reader`: the logs say `can't open '/config/app.conf'`. What key does the ConfigMap have?
- `cache`: Last State is `OOMKilled` (exit code 137).

## Hint 3
- `kubectl -n t02 edit deploy web` and change the livenessProbe `port: 8080` to `port: 80`.
- Rename the key: `kubectl -n t02 edit cm reader-config` (`app.cfg` → `app.conf`), then `kubectl -n t02 rollout restart deploy reader`.
- `kubectl -n t02 set resources deploy cache --limits=memory=128Mi`, then `echo OOMKilled > ~/cka-answers/t02-cache-reason.txt`.
