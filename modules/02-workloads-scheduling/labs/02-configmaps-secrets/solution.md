# Solution 02-02

```bash
k -n w02 create cm app-config --from-literal=APP_MODE=prod --from-literal=APP_PORT=8080 --from-file=$HOME/cka-labs/w02/settings.ini
k -n w02 create secret generic db-creds --from-literal=username=admin --from-literal='password=S3cr3t!'
k -n w02 create cm release --from-literal=version=1.0 $do > release.yaml   # add top-level line: immutable: true
k apply -f release.yaml
k -n w02 run app --image=busybox:1.37 $do --command -- sleep 3600 > app.yaml   # then add env/envFrom/volumes (Hint 3)
k apply -f app.yaml
k -n w02 exec app -- sh -c 'echo $MODE $username; cat /etc/app/settings.ini; ls /etc/creds'
k -n w02 patch cm release -p '{"data":{"version":"2.0"}}'   # error: field is immutable
```

Notes:
- Secret values are base64-**encoded**, not encrypted. Encryption at rest is a separate API-server setting.
- `--from-literal='password=S3cr3t!'`: single quotes stop bash from expanding `!`.
