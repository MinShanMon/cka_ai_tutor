# Exam-day tactics

## First 2 minutes
```bash
alias k=kubectl                          # usually already set on task hosts
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
echo 'set ts=2 sw=2 sts=2 et ai' >> ~/.vimrc
```
`k` and completion are already set up on the exam hosts (LF Exam Tips). `$do`, `$now` and the vim line are **not**: you type them. Each `ssh` to a task host is a new shell, so the exports don't carry over: run them again there (check with `echo $do`), or type `--dry-run=client -o yaml` in full. If `$do` is empty, `k run … $do` **creates the real object**.

The practice sandbox is set up the same way (only `k` + completion), so type this block at the start of every session.

## Per task
1. **Copy the `kubectl config use-context ...` line first.** Running a task on the wrong cluster scores 0.
2. Read the namespace, the names and the output-file paths **twice**. Copy them from the question instead of typing them.
3. Use imperative commands with `$do`, then edit the YAML. Don't write YAML from scratch unless there's no generator.
4. **Verify before you move on:** `k get`, `k describe`, `curl`/`wget` from a pod, `cat` the output file.
5. **On SSH tasks:** `ssh <node>`, `sudo -i`, do the work, then `exit` twice. Nested SSH isn't supported.

## Time
- You get 2 hours for about 15–20 tasks, so budget roughly **6 minutes per task**.
- If a task passes **8 minutes**, flag it, write down what's left, and move on. Come back at the end.
- Do the high-weight tasks you know first. Troubleshooting tasks are often heavy: do the ones you can see through quickly.

## Partial credit
Tasks are scored on several checks. Create the objects with the right **names** even when you can't finish the whole task.

## Remote desktop gotchas (from the LF tips)
- Copy and paste in the terminal is Ctrl+Shift+C / Ctrl+Shift+V.
- Ctrl+W closes the browser tab. Use Ctrl+Alt+W.
- Insert is disabled. In vim, press `i`.
- Use one monitor only, and don't reboot the base host.

## Docs strategy
Use the kubernetes.io search box, never external search. The pages below cover most of the exam; see [docs-navigation.md](docs-navigation.md).
