# Lab 02-02 · ConfigMaps and Secrets (12 min)

**Goal:** create config objects imperatively and consume them as env vars and as files.
**Docs:** https://kubernetes.io/docs/concepts/configuration/configmap/ · https://kubernetes.io/docs/concepts/configuration/secret/ · https://kubernetes.io/docs/tasks/configure-pod-container/configure-pod-configmap/

## Task (namespace `w02`)
1. ConfigMap `app-config` containing:
   - literal `APP_MODE=prod`
   - literal `APP_PORT=8080`
   - the file `~/cka-labs/w02/settings.ini`, as key `settings.ini`
2. Secret `db-creds` (generic) with `username=admin` and `password=S3cr3t!`.
3. Pod `app` (image `busybox:1.37`, command `sleep 3600`) that has:
   - env var `MODE`, taken from key `APP_MODE` of `app-config`
   - **all** keys of `db-creds` as env vars (`username`, `password`)
   - key `settings.ini` of ConfigMap `app-config` mounted as the file `/etc/app/settings.ini`
   - Secret `db-creds` mounted read-only at `/etc/creds`
4. ConfigMap `release` with `version=1.0` that **can't be changed** after creation.
