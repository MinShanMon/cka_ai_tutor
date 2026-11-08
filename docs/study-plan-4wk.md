# 4-week plan (intensive: ~1 sandbox session per day, 6 days a week)

Each line is one 50-minute session pack or mock part. **Local** means you need the Mac lab (2 hours, or snapshot restores).

| Day | Week 1: foundations | Week 2: networking + cluster | Week 3: troubleshooting | Week 4: exam simulation |
|---|---|---|---|---|
| 1 | Pack 01 Deployments & config | Pack 06 NetworkPolicy | Pack 11 Troubleshoot apps I | mock-01 part-a |
| 2 | Pack 02 Scheduling | Pack 07 Ingress & Gateway | Pack 12 Troubleshoot apps II | mock-01 part-b |
| 3 | Pack 03 Resources & autoscaling | Pack 08 Routing + Helm/Kustomize | Pack 13 Troubleshoot nodes | Revisits + sprint-03 |
| 4 | Pack 04 Storage | Pack 09 RBAC & CRDs | Pack 14 Troubleshoot control plane | mock-02 **full (local, 2h)** |
| 5 | Pack 05 Services & DNS | Pack 10 Cluster plumbing | Pack 15 etcd | Revisits of weakest domain |
| 6 | sprint-01 | sprint-02 | Pack 16 Upgrade (**local**) | mock-03 **full (local, 2h)** |
| 7 | rest / quiz review | rest / quiz review | rest / revisits | Exam |

Rules:
- Run `end-session.sh` every day and keep `tutor/progress.md` up to date. Let the tutor (`tutor/TUTOR_PROMPT.md`) reorder days based on your weak domains.
- Drills: `drills/kubectl-speed` at the start of every pack in week 1, then every other day.
- If a mock scores below 66%, put the two weakest domains' packs back in before the next mock.
