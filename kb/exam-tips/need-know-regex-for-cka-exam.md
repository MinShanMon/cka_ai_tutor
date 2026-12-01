---
question: "Do I need to know regex for the CKA exam?"
domain: exam-tips
tags: regex, grep, grep -o, grep -A -B, -i, linux skills, exam prep, ps aux
k8s: "1.37"
source: model + CKA curriculum (no regex/shell scripting domain)
refs: https://github.com/cncf/curriculum, https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 2
---

# Do I need to know regex for the CKA exam?

## Answer
No. Regex isn't an exam topic, and no task is graded on a regex. The CKA grades the **cluster state** and the answer files, not how you got there. grep is just a tool for finding things faster in long output (`--help`, `ps aux`, logs, `describe`). You can always fall back to scrolling or plain words.

What's worth knowing is a small kit. You'll use the same few patterns over and over:

| Pattern / flag | Meaning | Typical use |
|---|---|---|
| `grep word` | lines containing `word` | `k describe pod x \| grep Image` |
| `-i` | ignore case | `grep -i staticpod config.yaml` |
| `-A2` / `-B1` | also show 2 lines after / 1 line before | flag + its description in `--help` |
| `-o` | print only the matched part | cut one flag out of a long line |
| `-E 'a\|b'` | a OR b | `grep -E 'labels\|port'` |
| `--` | end of grep options (pattern starts with `-`) | `grep -- '--port='` |
| `.*` | anything | `grep 'image.*nginx'` |
| `[^ ]*` | everything up to the next space | `--config=[^ ]*` |
| `^` / `$` | start / end of the line | `grep '^ *image:'` |

That's about all of it. `ps aux | grep kubelet | grep -o -- '--config=[^ ]*'` is a shortcut. The plain way works just as well: `ps aux | grep kubelet`, then read the long line with your eyes.

## How to find it in the exam
1. Simplest first: `grep <word>`, then add `-i`, `-A`/`-B` if you need context.
2. Use `-o` and `[^ ]*` only to trim a long line.
3. `grep --help` is available in the exam terminal (`grep --help | grep -- -A`).

## Example
```bash
ps aux | grep kubelet                                   # plain: read the line yourself
ps aux | grep kubelet | grep -o -- '--config=[^ ]*'     # shortcut: just the flag
k run --help | grep -A1 -E -- '--(labels|port)='        # two flags + descriptions
```

## Check
If a grep returns nothing, drop parts of the pattern until it does. Or drop the grep and read the full output.

## Exam traps
- Spending minutes building a perfect regex. Time is the scarce resource. Plain `grep word` + reading is fine.
- A pattern that starts with `-` without `--` → grep error.
- `grep` is case-sensitive: `grep staticpod` misses `staticPodPath`. Add `-i`.

## Related
- kb/troubleshooting/ps-aux-grep-kubelet-grep-o-config-piece-by-piece.md
- Tutoring style: every lab's "How to find it" step 1 (`--help | grep`)

## Also asked as
- Do I need to know regex for the CKA exam? (2026-12-01)
- So, to take the CKA exam we need to understand all of the regex? for example that cli is using regex. (2026-12-01)
