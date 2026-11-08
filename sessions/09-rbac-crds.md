# RBAC & CRDs

**Pack 09 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Who may do what, plus operators.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 09            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [RBAC: Roles and RoleBindings](../modules/01-cluster-architecture/labs/01-rbac-roles/task.md) | Cluster Arch | 15 | `run-lab.sh 01 01` → `verify-lab.sh 01 01` · `hint.sh 01 01 1` |
| 2 | [ServiceAccounts, ClusterRoles, auth can-i](../modules/01-cluster-architecture/labs/02-sa-clusterrole/task.md) | Cluster Arch | 15 | `run-lab.sh 01 02` → `verify-lab.sh 01 02` · `hint.sh 01 02 1` |
| 3 | [CRDs and operators (cert-manager)](../modules/01-cluster-architecture/labs/03-crds-operators/task.md) | Cluster Arch | 15 | `run-lab.sh 01 03` → `verify-lab.sh 01 03` · `hint.sh 01 03 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
