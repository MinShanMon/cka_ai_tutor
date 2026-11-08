# Mock exams

| Kind | Folder | Time | Tasks | When to use it |
|---|---|---|---|---|
| Sprint | `sprint-01` … `sprint-03` | 50 min | 9 weighted tasks | Mid-way checks; fits one sandbox |
| Split mock, part A | `mock-0N/part-a` | 55 min | 9–10 | Exam simulation, one sandbox each |
| Split mock, part B | `mock-0N/part-b` | 55 min | 9 | Exam simulation, one sandbox each |
| Full mock | `mock-0N full` | 120 min | 18–19 | Locally only: both parts back to back, like the real 2-hour exam |

Together, parts A and B of each mock cover all five domains by exam weight. Across all mocks: Troubleshooting 32%, Cluster Architecture 21%, Services & Networking 20%, Workloads 17%, Storage 10%.

## Run one

```bash
start-mock.sh mock-01 part-a     # sets up every task (< 3 min) and starts a 55-min timer
#  -> open mock-exams/mock-01/part-a/questions.md
mock-task.sh 9                   # only for 🔧 tasks: sets that task up when you reach it
score-mock.sh                    # grades, prints per-task + domain scores, repairs the cluster
score-mock.sh --cleanup          # same, and deletes all lab/mock namespaces
```

## How it simulates the exam

- **Contexts:** the exam has several clusters. Here, `cluster1`–`cluster4` are kubeconfig contexts that all point at your one cluster, and every task has its own namespace. Each task starts with `kubectl config use-context clusterN` so the habit sticks. `score-mock.sh` restores your original context afterwards.
- **🔧 tasks** break shared infrastructure: the kubelet, the scheduler or the API server. On a single cluster that would block every other task, so they're set up only when you run `mock-task.sh <n>`. Do them last, as in the exam.
- **Partial credit:** each task has several checks, and you earn `weight × checks passed / checks`. The pass mark is **66%**, the current LF pass mark (see `docs/exam-facts.md`).
- **Solutions** are in `solutions/`. The start script never prints them. Open them only after scoring.

## Maintaining

The tasks are defined in `<mock>/<part>/tasks.tsv` (columns: n, weight, domain, context, type, args). Task types live in `lib/{workloads,cluster,network,storage,trouble}.sh`. Each type has a question (`_q`), `_setup`, `_verify`, `_sol` and an optional `_reset`. After editing, run `mock-exams/build.sh` to regenerate `questions.md` and `solutions/`.
