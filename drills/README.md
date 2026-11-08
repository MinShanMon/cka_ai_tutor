# Drills

Short, timed reps that build speed rather than understanding. Run one at the start or end of a session pack.

| Drill | Time | What it trains |
|---|---|---|
| [kubectl-speed](kubectl-speed/README.md) | 8 min (15 items) | Imperative commands, `$do`, `--dry-run`, jsonpath |
| [yaml-from-scratch](yaml-from-scratch/README.md) | 6–10 min (5 items) | Kinds that have no generator: NetworkPolicy, PV, PVC, HPA v2, Ingress TLS |

```bash
drills/kubectl-speed/setup.sh      # resets namespace "drill" and starts a stopwatch
# ... do the items ...
drills/kubectl-speed/check.sh      # PASS/FAIL per item + your time
```
Targets: kubectl-speed under 8 minutes, then under 6. yaml-from-scratch under 6.
