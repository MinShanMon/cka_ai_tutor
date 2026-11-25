## Hint 1
Run `kubectl create cm -h` and `kubectl create secret generic -h`. Both take `--from-literal` and `--from-file` as often as you like. For the pod, generate a skeleton with `kubectl run app --image=busybox:1.37 $do --command -- sleep 3600`. The task says "command", so `--command` puts it in `command:` (without it, it lands in `args:`).

## Hint 2
- A single key: `env: [{name: MODE, valueFrom: {configMapKeyRef: {name: app-config, key: APP_MODE}}}]`
- All keys: `envFrom: [{secretRef: {name: db-creds}}]`
- One file: a configMap volume with `items: [{key: settings.ini, path: settings.ini}]`, mounted at `/etc/app`. Or `subPath`.
- Immutable: the field `immutable: true`.

## Hint 3
```yaml
spec:
  containers:
  - name: app
    image: busybox:1.37
    command: [sleep, "3600"]
    env: [{name: MODE, valueFrom: {configMapKeyRef: {name: app-config, key: APP_MODE}}}]
    envFrom: [{secretRef: {name: db-creds}}]
    volumeMounts:
    - {name: cfg, mountPath: /etc/app}
    - {name: creds, mountPath: /etc/creds, readOnly: true}
  volumes:
  - {name: cfg, configMap: {name: app-config, items: [{key: settings.ini, path: settings.ini}]}}
  - {name: creds, secret: {secretName: db-creds}}
```
