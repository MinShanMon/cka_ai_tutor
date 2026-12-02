---
question: "Why does an answer-file task ask for one word (e.g. LimitRange) instead of the full error message?"
domain: exam-tips
tags: answer file,cka-answers,exam wording,error message,grading,stderr,redirect
k8s: "1.37"
source: model (public CKA format: tasks that say "write X to /opt/..."); real exam tasks are under NDA
refs: https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 1
---

# Why does an answer-file task ask for one word (e.g. LimitRange) instead of the full error message?

## Answer
Because the task tests **understanding, not copying**. Saving the error proves you ran the
command; writing `LimitRange` proves you can **read** the error and know which object caused
it. That's the skill troubleshooting needs: the error never says "LimitRange", it says
`maximum cpu usage per Container is 1`, and you have to connect that to the LimitRange `max`.

The grader also needs **one exact value** to compare against. A full error line is long, can
differ by kubectl version, file name (`error when creating "huge.yaml"`) or stdin, and is
easy to mistype. CKA answer-file tasks work the same way: "write the name of the pod using
the most CPU to `/opt/…`", "write the number of Ready nodes to …", one value per file.

| Error text | Write |
|---|---|
| `maximum cpu usage per Container is …` / `minimum …` | `LimitRange` |
| `exceeded quota: <name>, requested: … used: … limited: …` | `ResourceQuota` |
| `failed quota: <name>: must specify limits.cpu …` | `ResourceQuota` (fix: add a LimitRange with defaults, or set resources) |
| `Invalid value: … must be less than or equal to cpu limit` | neither: validation (request > limit) |

If a task **does** ask for the error itself, it says so ("save the error message to …").
Then redirect stderr: `k apply -f huge.yaml 2> ~/cka-answers/err.txt`.

## How to find it in the exam
1. Read what the answer file must contain: one word, a name, a number, or the output of a command.
2. Run the command, read the error, map it to its source (table above).
3. Write exactly that value, nothing else: `echo LimitRange > <file>`.

## Example
```bash
k -n w07 apply -f huge.yaml
# Error from server (Forbidden): ... maximum cpu usage per Container is 1, but limit is 2
echo LimitRange > ~/cka-answers/w07-rejected-by.txt
cat ~/cka-answers/w07-rejected-by.txt          # LimitRange
```

## Check
`cat <file>` prints only the expected value. Extra words (a full sentence, the error) fail an
exact-match check.

## Exam traps
- `>` saves stdout only. Errors go to stderr: use `2>` (or `&>` for both) if you must save one.
- Don't write more than asked: "one word" means one word.
- Spelling and case count: `LimitRange`, not `limitrange` or `Limit Range`.

## Related
- kb/workloads-scheduling/limitrange-cover-different-from-resourcequota.md
- kb/exam-tips/cka-exam-tasks-always-give-image-namespace-task-leave-details.md
- Lab 02-07 resources-quota Q6.

## Also asked as
- I don't understand this question. "Try to create pod huge requesting cpu: 2. It must be rejected. Write the word … (LimitRange or ResourceQuota) to ~/cka-answers/w07-rejected-by.txt." why it is ask to write LimitRange to the txt? it is better to write the respond of createing pod and it is return error like "Error from server (Forbidden): ... maximum cpu usage per Container is 1, but limit is 2" (2026-12-02)
