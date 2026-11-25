---
question: "{{question_yaml}}"
domain: {{domain}}
tags: {{tags}}
k8s: "{{k8s}}"
source: model
refs:
created: {{date}}
updated: {{date}}
last_asked: {{date}}
times_asked: 1
---

# {{question}}

## Answer
The short answer first, in 2–5 plain sentences. Then a small table or diagram if it helps recall.

## How to find it in the exam
1. `k <verb> --help | grep ...`: the exact grep, the lines it returns, and what to notice in them.
2. `k explain <path>`: step down one level at a time; read the type (`<[]Object>` = list) and `-required-`.
3. Docs page: kubernetes.io → <section> → <page>.

## Example
Commands or YAML in block style, with a comment on each line that matters.

## Check
The command that proves it works, and the output to expect.

## Exam traps
- …

## Related
- Labs, session packs or other kb entries.

## Also asked as
- {{question}} ({{date}})
