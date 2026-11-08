## Hint 1
Run `kubectl drain <node>` with no flags first and read the errors. Each one names the flag it needs.

## Hint 2
- `--ignore-daemonsets`: DaemonSet pods would be re-created at once, so drain skips them.
- `--delete-emptydir-data`: allows evicting pods that use emptyDir.
- `--force`: needed for pods with no controller (bare pods). They're deleted and never come back.

Drain uses the **Eviction API**, which honours PDBs. With `minAvailable: 3` and 4 replicas it evicts one pod at a time.

## Hint 3
```bash
N=$(cat ~/.cka-tutor/session/c10-node)
k drain $N --ignore-daemonsets --delete-emptydir-data --force
k get pods -n c10 -o wide        # nothing (except DS pods) on $N; cache Pending
k uncordon $N
k -n c10 get deploy
```
