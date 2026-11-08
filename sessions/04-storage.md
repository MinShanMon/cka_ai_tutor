# Storage

**Pack 04 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

The whole PV/PVC/StorageClass life cycle.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 04            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [PV and PVC: access modes, reclaim policy](../modules/04-storage/labs/01-pv-pvc/task.md) | Storage | 15 | `run-lab.sh 04 01` → `verify-lab.sh 04 01` · `hint.sh 04 01 1` |
| 2 | [StorageClass and dynamic provisioning](../modules/04-storage/labs/02-storageclass-dynamic/task.md) | Storage | 15 | `run-lab.sh 04 02` → `verify-lab.sh 04 02` · `hint.sh 04 02 1` |
| 3 | [Volume types and volume expansion](../modules/04-storage/labs/03-volume-types-expansion/task.md) | Storage | 15 | `run-lab.sh 04 03` → `verify-lab.sh 04 03` · `hint.sh 04 03 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
