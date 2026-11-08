# Solution 01-10

```bash
N=$(cat ~/.cka-tutor/session/c10-node)
k drain $N
#   error: cannot delete DaemonSet-managed Pods (use --ignore-daemonsets)
#   cannot delete Pods with local storage (use --delete-emptydir-data)
#   cannot delete Pods that declare no controller (use --force)
k drain $N --ignore-daemonsets --delete-emptydir-data --force
k get node $N                    # Ready,SchedulingDisabled
k uncordon $N
k -n c10 get deploy,pods -o wide
```

| Command | What it does |
|---|---|
| `cordon` | Marks the node unschedulable. Running pods stay where they are |
| `drain` | Cordons the node, then evicts its pods while respecting PDBs |
| `uncordon` | Makes the node schedulable again. Pods **don't** move back by themselves |
