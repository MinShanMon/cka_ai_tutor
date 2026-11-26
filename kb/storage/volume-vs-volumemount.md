---
question: "What is a volume vs a volumeMount, and how do they connect?"
domain: storage
tags: volume, volumes, volumemount, volumeMounts, mountPath, readOnly, subPath, items, emptydir, hostpath, configmap, secret, persistentvolumeclaim, pvc
k8s: "1.37"
source: model + checked with k explain and --dry-run=server on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/storage/volumes/ , https://kubernetes.io/docs/tasks/configure-pod-container/configure-pod-configmap/#add-configmap-data-to-a-volume
created: 2026-11-25
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 7
---

# What is a volume vs a volumeMount, and how do they connect?

## Answer
A **volume** says *what* storage the pod gets: an emptyDir, a ConfigMap, a Secret, a PVC, a host directory. It is declared once per pod, in `spec.volumes`.
A **volumeMount** says *where* one container sees that volume: a path inside that container's filesystem. It is declared per container, in `spec.containers[].volumeMounts`.
The two are joined **by name**: `volumeMounts[].name` must equal a `volumes[].name`.

Think of a volume as a USB drive plugged into the pod, and a volumeMount as the folder where one container opens that drive. One volume can be mounted by several containers, each at its own path.

```
spec:
├── volumes:                 ← WHAT (pod level, sibling of containers)
│   - name: conf ─────────────────┐
│     configMap: {name: web-conf} │   joined by name
└── containers:                   │
    - name: web                   │
      volumeMounts:               │
      - name: conf  ◄─────────────┘
        mountPath: /etc/web  ← WHERE (inside this container)
```

Volume types that come up in the CKA:

| Type | What it gives the pod | Lives as long as |
|---|---|---|
| `emptyDir` | an empty scratch directory, shared by the pod's containers | the pod (survives container restarts) |
| `hostPath` | a directory or file from the node | the node |
| `configMap` / `secret` | each key as a file | the ConfigMap / Secret |
| `persistentVolumeClaim` | the PV bound to that PVC | the PV (reclaim policy) |
| `projected` | several sources (configMap, secret, downwardAPI, serviceAccountToken) merged into one directory | the sources |

volumeMount fields (`k explain pod.spec.containers.volumeMounts`): `name` and `mountPath` are required. `readOnly` makes this mount read-only. `subPath` mounts one file or subdirectory of the volume instead of its root.

ConfigMap and Secret volumes: by default **every key becomes a file** in `mountPath`. Two ways to get a single file at an exact path:

| | `items` (in the volume) | `subPath` (in the mount) |
|---|---|---|
| What you write | `items: [{key: nginx.conf, path: nginx.conf}]` | `mountPath: /etc/web/nginx.conf` + `subPath: nginx.conf` |
| Other files in `mountPath` | hidden: the whole directory is replaced | kept: only that one file is added |
| Live updates when the ConfigMap changes | yes (after the kubelet sync, ~1 min) | **no** |

### The task says "mount file X" but doesn't name the volume type
Then the type is already decided by **where X lives in the cluster**. Find the object that holds a key named X. Lab 02-02 example (old wording, since made explicit): "`settings.ini` mounted as the file `/etc/app/settings.ini`" named no type, but Q1 created ConfigMap `app-config` with `--from-file=…/settings.ini`, which made `settings.ini` a **key** of that ConfigMap. So the volume is `configMap: name: app-config`, with `items` picking that one key.

```
~/cka-labs/w02/settings.ini  (on your laptop / the exam host, NOT on the nodes)
        │  k create cm app-config --from-file=…   ← content is copied once
        ▼
ConfigMap app-config, data key "settings.ini"     ← the pod reads from HERE
        │  volume: configMap app-config, items: key settings.ini → path settings.ini
        ▼
/etc/app/settings.ini inside the container
```

- It can't be `hostPath`: that reads a path on the **node** running the pod, and the file was never on the nodes.
- The task names the type for `db-creds` ("Secret `db-creds`") only because that object is mounted whole. For one file, it names the **key**, and you look up which object holds it.
- How to find it: `k -n w02 describe cm app-config` lists the keys under `Data` (`APP_MODE`, `APP_PORT`, `settings.ini`). If you don't know which object holds it: `k -n w02 get cm,secret -o yaml | grep -E '^    (settings\.ini|name):'`. The key's line appears just before that object's `name:`.

## How to find it in the exam
`k run` and `k create deploy` have no volume flags (`k run --help | grep -ic volume` prints `0`). Generate with `$do`, then add the volume by hand, using explain:
1. `k explain pod.spec.volumes | grep -E '^  (name|configMap|secret|emptyDir|hostPath|persistentVolumeClaim|projected)\b'` lists the types. `name <string> -required-` is the one field every volume needs.
2. `k explain pod.spec.volumes.secret | grep -E '^  (secretName|name)\b'` returns `secretName`. The same grep on `pod.spec.volumes.configMap` returns `name`.
3. `k explain pod.spec.volumes.configMap.items` shows `key` and `path`, both `-required-`.
4. `k explain pod.spec.containers.volumeMounts | grep -E -- '-required-|readOnly|subPath\b'` shows `mountPath` and `name` as required, plus `readOnly` and `subPath`.
5. Docs page: kubernetes.io → Concepts → Storage → Volumes (one section per type, each with an example). For ConfigMaps: Tasks → Configure Pods and Containers → Configure a Pod to Use a ConfigMap → "Add ConfigMap data to a Volume".

## Example
Two containers share an emptyDir, and nginx gets one file from a ConfigMap:
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
  - name: web
    image: nginx:1.30-alpine
    volumeMounts:
    - name: conf                  # must match a volumes[].name
      mountPath: /etc/nginx/conf.d/default.conf
      subPath: default.conf       # one file; the rest of conf.d stays
      readOnly: true
    - name: shared
      mountPath: /usr/share/nginx/html
  - name: writer
    image: busybox:1.37
    command: ["sh", "-c", "while true; do date > /out/index.html; sleep 5; done"]
    volumeMounts:
    - name: shared                # same volume, different path
      mountPath: /out
  volumes:                        # under spec, next to containers
  - name: conf
    configMap:
      name: web-conf              # configMap → name
  - name: shared
    emptyDir: {}
```
For a Secret, the volume is `secret:` with `secretName: <name>`, not `name:`.

## YAML per volume type
Each pair: the entry under `spec.volumes`, then the entry under `containers[].volumeMounts`. All six together passed `--dry-run=server` on v1.37.2.

| Type | Key field(s) | Typical mount |
|---|---|---|
| emptyDir | `emptyDir: {}` (optional `sizeLimit`, `medium: Memory`) | `mountPath: /scratch` |
| hostPath | `path`, `type` (`Directory`, `DirectoryOrCreate`, `File`, `FileOrCreate`, …) | often `readOnly: true` |
| configMap | `name`, optional `items` (`key` → `path`), `defaultMode` | `mountPath: /etc/app` |
| secret | **`secretName`**, optional `items`, `defaultMode` | `readOnly: true` |
| persistentVolumeClaim | `claimName` | `mountPath: /data` |
| projected | `sources:` list of `configMap` / `secret` (**`name`** here!) / `downwardAPI` / `serviceAccountToken` | `readOnly: true` |

```yaml
  volumes:
  - name: scratch            # emptyDir: empty dir, deleted with the pod
    emptyDir:
      sizeLimit: 100Mi       # optional; "emptyDir: {}" is enough
  - name: node-logs          # hostPath: a path on the node the pod runs on
    hostPath:
      path: /var/log
      type: Directory        # must already exist; DirectoryOrCreate creates it
  - name: conf               # configMap: keys become files
    configMap:
      name: app-config
      items:                 # optional: only these keys, under these file names
      - key: settings.ini
        path: settings.ini
  - name: creds              # secret: same as configMap, but secretName
    secret:
      secretName: db-creds
      defaultMode: 0400      # file permissions (octal in YAML)
  - name: data               # PVC: the PV bound to this claim
    persistentVolumeClaim:
      claimName: data-pvc
  - name: all-in-one         # projected: several sources in one directory
    projected:
      sources:
      - configMap:
          name: app-config
      - secret:
          name: db-creds     # name here, NOT secretName
```
```yaml
    volumeMounts:            # inside the container
    - name: scratch
      mountPath: /scratch
    - name: node-logs
      mountPath: /node-logs
      readOnly: true
    - name: conf
      mountPath: /etc/app    # → /etc/app/settings.ini
    - name: creds
      mountPath: /etc/creds
      readOnly: true
    - name: data
      mountPath: /data
    - name: all-in-one
      mountPath: /etc/bundle
      readOnly: true
```

## Where do the files actually live?
Not in a folder you created, and not on every node. The chain for a ConfigMap/Secret volume:

```
kubectl create cm/secret ──► API server ──► etcd            (the real data: an API object, not a file)
                                   │
          pod scheduled to node X  ▼
kubelet on node X fetches the object and writes it to:
  /var/lib/kubelet/pods/<pod-UID>/volumes/kubernetes.io~configmap/<volume-name>/   (disk)
  /var/lib/kubelet/pods/<pod-UID>/volumes/kubernetes.io~secret/<volume-name>/      (tmpfs = RAM, never on disk)
                                   │
                                   ▼  bind mount
inside the container: <mountPath>, e.g. /etc/app/settings.ini
```

- Only the node **running the pod** has the files: `k get pod -o wide` → NODE. Other nodes have nothing.
- The folder is named by the pod's **UID**: `k get pod app -o jsonpath='{.metadata.uid}'`.
- Inside it, each key is a symlink → `..data` → a timestamped folder. On a ConfigMap change the kubelet writes a new folder and swaps `..data` atomically: that is how mounted files update.
- When the pod is deleted, the folder is deleted. The original file you used in `kubectl create cm --from-file=~/cka-labs/w02/settings.ini` is not used after creation: its content was copied into the ConfigMap.
- No pod using the volume → no files anywhere. Searching the node for `settings.ini` finds nothing until a pod with that volume runs there.

Seen on the lab cluster (v1.37.2): pod on cka-w2 → `/var/lib/kubelet/pods/539b2afd-…/volumes/kubernetes.io~projected/kube-api-access-6nxlt/` with `ca.crt`, `namespace`, `token` → `..data/…`, mounted as tmpfs.

```bash
k get pod app -n w02 -o wide                                      # which node
k get pod app -n w02 -o jsonpath='{.metadata.uid}'                # the pod UID
ssh <node> sudo ls /var/lib/kubelet/pods/<UID>/volumes/           # kubernetes.io~configmap, ~secret, ~projected
k exec app -n w02 -- ls -la /etc/app                              # the same files, seen from inside
```

## Check
```bash
k describe pod web | grep -A3 Mounts:        # "/usr/share/nginx/html from shared (rw)", "(ro)" when readOnly
k get pod web -o jsonpath='{range .spec.containers[0].volumeMounts[*]}{.name} {.mountPath} {.readOnly}{"\n"}{end}'
k exec web -c web -- ls /usr/share/nginx/html
k exec web -c web -- touch /etc/nginx/conf.d/x   # on a readOnly mount: "Read-only file system"
```

## Exam traps
- A misspelled key is rejected by strict decoding: `strict decoding error: unknown field "spec.containers[0].volumeMount"`. The field is plural: `volumeMounts` (and `volumes`). The error's path tells you where to look: `spec.containers[0]` = the first container. Fix it with `k explain pod.spec.containers | grep -A1 -i '^  volume'`.
- A name that doesn't match is rejected: `spec.containers[0].volumeMounts[0].name: Not found: "cache"`. Run `k apply -f pod.yaml --dry-run=server` to catch it.
- `volumes` goes under `spec`, next to `containers`, not inside a container. `volumeMounts` goes inside each container. Both are lists, so entries start with `-`.
- Secret volumes use `secretName`, ConfigMap volumes use `name`.
- Mounting over an existing directory hides what the image had there. Mount at `/etc/app`, never at `/etc`.
- `subPath` mounts don't get ConfigMap/Secret updates. Use `items` when live updates matter.
- ConfigMap and Secret files are read-only anyway, but if the task says "read-only", set `readOnly: true` on the mount. Checkers read that field.
- "Mount file X" with no type named: X is a key in an existing ConfigMap/Secret. Find it with `k describe cm`. Don't reach for `hostPath`: the file you passed to `--from-file` isn't on the nodes.
- `emptyDir` is deleted with the pod, not with the container. A restarted container still sees the data.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q3: `settings.ini` as the file `/etc/app/settings.ini`, Secret `db-creds` read-only at `/etc/creds`.
- Module 04 Storage (PV, PVC, StorageClass): `modules/04-storage/README.md`
- [k run: command vs args](../workloads-scheduling/k-run-command-vs-args.md): how the lab's `app` pod skeleton is generated.

## Also asked as
- What is a volume vs a volumeMount, and how do they connect? (2026-11-25)
- Help me to explain about the volume and volume mount (2026-11-25)
- can you show me what is look like in yaml for each type? (2026-11-25)
- explain this yaml code (pod app volumes) (2026-11-25)
- where does the file exist when using volumes? I checked, it is not under the node. Where is it from? (2026-11-25)
- According to the question, settings.ini is file or what? it tell to mount but it never tell the type like secret db-creds. (2026-11-26)
- k apply --dry-run=server: strict decoding error: unknown field "spec.containers[0].volumeMount" (2026-11-26)
- same strict decoding error again: unknown field "spec.containers[0].volumeMount" (line not fixed yet) (2026-11-26)
