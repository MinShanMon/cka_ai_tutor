---
question: "k run: when do the words after -- go into command: and when into args:?"
domain: workloads-scheduling
tags: kubectl run, command, args, kubectl create, job, cronjob, deployment, container
k8s: "1.37"
source: model + checked on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/tasks/inject-data-application/define-command-argument-container/
created: 2026-11-25
updated: 2026-11-25
last_asked: 2026-11-25
times_asked: 1
---

# k run: when do the words after -- go into command: and when into args:?

## Answer
`k run` puts everything after `--` into **`args:`** by default. With `--command` it goes into **`command:`** instead.
`k create deployment|job|cronjob … -- X` always fills **`command:`**. Those commands have no `--command` flag.

| You type | Generated field | What runs |
|---|---|---|
| `k run app --image=busybox:1.37 -- sleep 3600` | `args: [sleep, "3600"]` | the image's ENTRYPOINT, with these args (replaces CMD) |
| `k run app --image=busybox:1.37 --command -- sleep 3600` | `command: [sleep, "3600"]` | `sleep 3600` (replaces ENTRYPOINT) |
| `k create job j --image=busybox:1.37 -- sleep 3600` | `command: [sleep, "3600"]` | `sleep 3600` |

Match the task's wording. "with command `sleep 3600`" → `--command`. "busybox, running sleep 3600" → plain `--`. busybox has no ENTRYPOINT, so both forms run sleep, but a checker that reads `command:` only passes the first.

## How to find it in the exam
1. `k run --help | grep -B1 -- '--image=nginx.*-- <'` shows the two examples and their comments:
   ```
     # Start the nginx pod using the default command, but use custom arguments (arg1 .. argN) for that command
     kubectl run nginx --image=nginx -- <arg1> <arg2> ... <argN>
     # Start the nginx pod using a different command and custom arguments
     kubectl run nginx --image=nginx --command -- <cmd> <arg1> ... <argN>
   ```
   Notice "default command, but … custom arguments" (args) vs "a different command" (`--command`).
2. `k run --help | grep -A1 -- '--command='` shows the flag:
   `If true and extra arguments are present, use them as the 'command' field in the container, rather than the 'args' field which is the default.`
3. `k create job --help | grep -A1 'Usage:'` shows `-- [COMMAND] [args...]`, so create always fills `command:`.
4. `k explain pod.spec.containers.command` says "Entrypoint array … The container image's ENTRYPOINT is used if this is not provided". `k explain pod.spec.containers.args` says "Arguments to the entrypoint. The container image's CMD is used if this is not provided". Both are `<[]string>`.
5. Docs page: kubernetes.io → Tasks → Inject Data Into Applications → Define a Command and Arguments for a Container.

## Example
```bash
export do="--dry-run=client -o yaml"
k run app --image=busybox:1.37 -n w02 $do --command -- sleep 3600 > ~/cka-labs/w02/app.yaml
```
```yaml
spec:
  containers:
  - command:          # from --command; without it this line reads "- args:"
    - sleep
    - "3600"          # quoted: args/command are lists of strings
    image: busybox:1.37
    name: app
```

## Check
```bash
grep -A2 -E 'command:|args:' ~/cka-labs/w02/app.yaml
```
Expected: `- command:` followed by `- sleep` and `- "3600"`. If it shows `- args:`, you left out `--command`.

## Exam traps
- `$do` must come **before** `--`. Everything after `--` goes to the container, so `k run app --image=busybox -- sleep 3600 $do` creates the pod for real, with `--dry-run=client -o yaml` as extra args.
- Hand-written `- 3600` without quotes is a number. The API rejects it, because `args` and `command` are `[]string`. Quote it.
- `command:` replaces the image ENTRYPOINT; `args:` only replaces CMD. With an image like nginx, `-- sleep 3600` passes `sleep 3600` to nginx's entrypoint script.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q3 (`modules/02-workloads-scheduling/labs/02-configmaps-secrets/task.md`)

## Also asked as
- k run: when do the words after -- go into command: and when into args:? (2026-11-25)
