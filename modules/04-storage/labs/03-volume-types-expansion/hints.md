## Hint 1
- emptyDir: `emptyDir: {medium: Memory, sizeLimit: 64Mi}`.
- projected: `projected: {sources: [{configMap: ...}, {secret: ...}, {downwardAPI: ...}]}`.

## Hint 2
- `allowVolumeExpansion` is one of the few StorageClass fields you're allowed to change. Patch it, then patch the PVC's `spec.resources.requests.storage`.
- `kubectl describe pvc grow` shows whether a resize is pending.

## Hint 3
```bash
k patch sc growable -p '{"allowVolumeExpansion":true}'
k -n s03 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"200Mi"}}}}'
```
```yaml
volumes:
- name: b
  projected:
    sources:
    - configMap: {name: cfg, items: [{key: app.conf, path: app.conf}]}
    - secret: {name: sec, items: [{key: token, path: token}]}
    - downwardAPI: {items: [{path: labels, fieldRef: {fieldPath: metadata.labels}}]}
```
