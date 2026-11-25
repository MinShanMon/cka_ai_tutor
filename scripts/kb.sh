#!/usr/bin/env bash
# Knowledge base (kb/): every study question asked in chat is answered KB-first, then saved here.
#   kb.sh search <words...>                  ranked matches: score, terms matched, file, question
#   kb.sh show <file | words...>             print one entry (the best match when given words)
#   kb.sh new <domain> "<question>" ["tags"] create an entry from kb/_template.md, print its path
#   kb.sh asked <file> "<wording>"           log a repeat: add the wording, bump times_asked
#   kb.sh list [domain]                      one line per entry
#   kb.sh index                              rebuild kb/INDEX.md
#   kb.sh commit [--hook]                    git-commit only kb/, message built from the changed entries
#   kb.sh hook                               Claude Code UserPromptSubmit hook (hook JSON on stdin)
# Domains: cluster-architecture workloads-scheduling services-networking storage troubleshooting exam-tips
# Bash 3.2 + awk only. Works in the sandbox too (bootstrap puts scripts/ on PATH).
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"

KB="${CKA_KB:-$CKA_ROOT/kb}"
KB_BASE="$(cd "$(dirname "$KB")" && pwd)"
KB_NAME="$(basename "$KB")"
DOMAINS="cluster-architecture workloads-scheduling services-networking storage troubleshooting exam-tips"
TODAY="$(date +%Y-%m-%d)"

# Entry files, relative to KB_BASE (kb/<domain>/<slug>.md). Empty if the KB has none yet.
entries() {
  (cd "$KB_BASE" && find "$KB_NAME" -mindepth 2 -type f -name '*.md' ! -name '._*' ! -name '_*' 2>/dev/null | sort) || true
}

# Score every entry against the query in $KBQ. Prints: score<TAB>hits/n<TAB>file<TAB>question
# Terms found in the head (front matter, title, "Also asked as") count 3, in the body 1.
# shellcheck disable=SC2016  # awk program: $ fields are awk's, not the shell's
SCORE_AWK='
function norm(s) { s = tolower(s); gsub(/[^a-z0-9.-]/, " ", s); return s }
function stem(w) {
  if (length(w) >= 5 && w ~ /ies$/) return substr(w, 1, length(w) - 3) "y"
  if (length(w) >= 5 && w ~ /sses$/) return substr(w, 1, length(w) - 2)
  if (length(w) >= 4 && w ~ /s$/ && w !~ /ss$/) return substr(w, 1, length(w) - 1)
  return w
}
function has(txt, alts,   k, m, A) {
  m = split(alts, A, "|")
  for (k = 1; k <= m; k++) {
    if (length(A[k]) <= 3) { if (index(txt, " " A[k] " ") || index(txt, " " A[k] "s ")) return 1 }
    else if (index(txt, A[k])) return 1
  }
  return 0
}
function unq(s) { sub(/^[ \t]*"/, "", s); sub(/"[ \t]*$/, "", s); gsub(/\\"/, "\"", s); return s }
function flush(   i, s, hits) {
  if (file == "") return
  s = 0; hits = 0
  for (i = 1; i <= n; i++) {
    if (has(H, T[i])) { s += 3; hits++ } else if (has(B, T[i])) { s += 1; hits++ }
  }
  if (s > 0) printf "%d\t%d/%d\t%s\t%s\n", s, hits, n, file, title
}
BEGIN {
  m = split("a an and are as at be but by can could do does did for from get got have how i if in into is it its me my of on or our should so than that the their them then there these this those to up use using was we what whats when where which while who why will with would you your about after again also any been before being both each more most much need not now only other over same some such too under until very want way just like please tell explain mean means know show give make work works difference vs versus between cka kubernetes k8s", S, " ")
  for (i = 1; i <= m; i++) SW[S[i]] = 1
  m = split("svc:service cm:configmap deploy:deployment ns:namespace pv:persistentvolume pvc:persistentvolumeclaim netpol:networkpolicy sa:serviceaccount ds:daemonset sts:statefulset rs:replicaset hpa:horizontalpodautoscaler crd:customresourcedefinition ing:ingress ep:endpoint sc:storageclass cj:cronjob rb:rolebinding crb:clusterrolebinding", P, " ")
  for (i = 1; i <= m; i++) { split(P[i], kv, ":"); AL[kv[1]] = kv[1] "|" kv[2]; AL[kv[2]] = kv[1] "|" kv[2] }
  m = split(norm(ENVIRON["KBQ"]), W, " "); n = 0
  for (i = 1; i <= m; i++) {
    w = W[i]; gsub(/^[.-]+|[.-]+$/, "", w)
    if (length(w) < 2 || (w in SW)) continue
    w = stem(w); t = (w in AL) ? AL[w] : w
    if (t in SEEN) continue
    SEEN[t] = 1; T[++n] = t
  }
  if (n == 0) exit
  file = ""
}
FNR == 1 { flush(); file = FILENAME; H = " "; B = " "; fm = 0; sec = ""; title = "" }
FNR == 1 && /^---[ \t]*$/ { fm = 1; next }
fm == 1 && /^---[ \t]*$/ { fm = 2; next }
fm == 1 {
  if ($0 ~ /^question:/) { title = $0; sub(/^question:/, "", title); title = unq(title) }
  H = H norm($0) " "; next
}
/^# / { H = H norm($0) " "; next }
/^## / { sec = tolower($0) }
sec ~ /also asked as/ { H = H norm($0) " "; next }
{ B = B norm($0) " " }
END { flush() }
'

# rank <max> <words...>: scored matches, best first
rank() {
  local max=$1; shift
  local files; files=$(entries)
  [ -n "$files" ] || return 0
  # shellcheck disable=SC2086  # entry paths never contain spaces (slugs)
  (cd "$KB_BASE" && KBQ="$*" awk "$SCORE_AWK" $files) | sort -t "$(printf '\t')" -k1,1nr -k3,3 | head -n "$max"
}

cmd_search() {
  [ $# -gt 0 ] || die "usage: kb.sh search <words...>"
  local out; out=$(rank 10 "$@")
  if [ -z "$out" ]; then echo "No KB entry matches: $*"; return 0; fi
  printf '%5s  %-5s  %s\n' score terms "file  (question)"
  printf '%s\n' "$out" | awk -F '\t' '{ printf "%5d  %-5s  %s  (%s)\n", $1, $2, $3, $4 }'
}

# resolve <file-ish>: accept kb/x/y.md, x/y.md, y.md or an absolute path
resolve() {
  local f=$1 hit
  for c in "$f" "$KB_BASE/$f" "$KB/$f"; do [ -f "$c" ] && { echo "$c"; return 0; }; done
  hit=$(cd "$KB_BASE" && find "$KB_NAME" -mindepth 2 -type f -name "$(basename "$f")" | head -1)
  [ -n "$hit" ] && { echo "$KB_BASE/$hit"; return 0; }
  return 1
}

cmd_show() {
  [ $# -gt 0 ] || die "usage: kb.sh show <file | words...>"
  local f
  if [ $# -eq 1 ] && f=$(resolve "$1"); then cat "$f"; return 0; fi
  f=$(rank 1 "$@" | cut -f3)
  [ -n "$f" ] || die "no KB entry matches: $*"
  printf '%s==> %s%s\n' "$C_BLD" "$f" "$C_OFF"
  cat "$KB_BASE/$f"
}

valid_domain() { case " $DOMAINS " in *" $1 "*) return 0;; *) return 1;; esac; }

slugify() {
  printf '%s\n' "$1" | awk '{
    s = tolower($0); gsub(/[^a-z0-9]+/, " ", s); n = split(s, W, " ")
    split("a an and are be can do does how i in is it of on or the to what whats when which why with you", X, " ")
    for (i in X) SW[X[i]] = 1
    out = ""
    for (i = 1; i <= n; i++) {
      if (W[i] in SW) continue
      if (length(out) + length(W[i]) > 60) break
      out = (out == "") ? W[i] : out "-" W[i]
    }
    print (out == "") ? "entry" : out
  }'
}

cmd_new() {
  [ $# -ge 2 ] || die "usage: kb.sh new <domain> \"<question>\" [\"tag, tag\"]   domains: $DOMAINS"
  local domain=$1 question=$2 tags=${3:-} slug f similar
  valid_domain "$domain" || die "unknown domain '$domain'. Use one of: $DOMAINS"
  [ -n "$question" ] || die "empty question"
  slug=$(slugify "$question")
  f="$KB_NAME/$domain/$slug.md"
  [ ! -e "$KB_BASE/$f" ] || die "$f already exists. Update it, or log a repeat: kb.sh asked $f \"<wording>\""
  similar=$(rank 3 "$question")
  if [ -n "$similar" ]; then
    warn "similar entries exist. If one covers this question, delete $f and use 'kb.sh asked' instead:"
    printf '%s\n' "$similar" | awk -F '\t' '{ printf "  %3d  %s  (%s)\n", $1, $3, $4 }' >&2
  fi
  mkdir -p "$KB/$domain"
  KB_Q="$question" KB_D="$domain" KB_T="$tags" KB_DATE="$TODAY" KB_K8S="$K8S_EXAM_MINOR" awk '
    function rep(s, k, v,   i) { while ((i = index(s, k)) > 0) s = substr(s, 1, i - 1) v substr(s, i + length(k)); return s }
    function esc(s,   o, i) { o = ""; while ((i = index(s, "\"")) > 0) { o = o substr(s, 1, i - 1) "\\\""; s = substr(s, i + 1) }; return o s }
    BEGIN { qy = esc(ENVIRON["KB_Q"]) }
    {
      l = $0
      l = rep(l, "{{question_yaml}}", qy)
      l = rep(l, "{{question}}", ENVIRON["KB_Q"])
      l = rep(l, "{{domain}}", ENVIRON["KB_D"])
      l = rep(l, "{{tags}}", ENVIRON["KB_T"])
      l = rep(l, "{{date}}", ENVIRON["KB_DATE"])
      l = rep(l, "{{k8s}}", ENVIRON["KB_K8S"])
      print l
    }' "$KB/_template.md" > "$KB_BASE/$f"
  cmd_index >/dev/null
  echo "$f"
}

cmd_asked() {
  [ $# -ge 2 ] || die "usage: kb.sh asked <file> \"<wording as the user asked it>\""
  local f tmp
  f=$(resolve "$1") || die "no such KB entry: $1"
  tmp="$f.tmp"
  KB_W="$2" KB_DATE="$TODAY" awk '
    BEGIN { w = ENVIRON["KB_W"]; lw = tolower(w) }
    NR == 1 && /^---[ \t]*$/ { fm = 1; print; next }
    fm == 1 && /^---[ \t]*$/ { fm = 2; print; next }
    fm == 1 && /^times_asked:/ { n = $2 + 1; print "times_asked: " n; next }
    fm == 1 && /^last_asked:/ { print "last_asked: " ENVIRON["KB_DATE"]; next }
    /^## Also asked as/ { sec = 1 }
    sec && index(tolower($0), "- " lw " (") == 1 { dup = 1 }
    { print }
    END {
      if (dup) exit
      if (!sec) print "\n## Also asked as"
      print "- " w " (" ENVIRON["KB_DATE"] ")"
    }' "$f" > "$tmp" && mv "$tmp" "$f"
  cmd_index >/dev/null
  echo "logged: ${f#"$KB_BASE"/}"
}

# Front-matter fields of every entry: domain<TAB>question<TAB>tags<TAB>times<TAB>last<TAB>file
collect() {
  local files; files=$(entries)
  [ -n "$files" ] || return 0
  # shellcheck disable=SC2086
  (cd "$KB_BASE" && awk '
    function unq(s) { sub(/^[ \t]*"/, "", s); sub(/"[ \t]*$/, "", s); gsub(/\\"/, "\"", s); return s }
    function v(s) { sub(/^[a-z_]+:[ \t]*/, "", s); return s }
    function out() { if (f != "") printf "%s\t%s\t%s\t%s\t%s\t%s\n", d, q, t, c, l, f }
    FNR == 1 { out(); f = FILENAME; n = split(f, P, "/"); d = P[n - 1]; q = ""; t = ""; c = "1"; l = ""; fm = 0 }
    FNR == 1 && /^---/ { fm = 1; next }
    fm == 1 && /^---/ { fm = 2 }
    fm == 1 && /^question:/ { q = unq(v($0)) }
    fm == 1 && /^tags:/ { t = v($0) }
    fm == 1 && /^times_asked:/ { c = v($0) }
    fm == 1 && /^last_asked:/ { l = v($0) }
    END { out() }' $files)
}

cmd_list() {
  local rows; rows=$(collect)
  [ -n "$rows" ] || { echo "The KB is empty."; return 0; }
  printf '%s\n' "$rows" | awk -F '\t' -v d="${1:-}" '(d == "" || $1 == d) { printf "%-22s %3sx  %s  (%s)\n", $1, $4, $6, $2 }'
}

cmd_index() {
  local rows total out="$KB/INDEX.md"
  rows=$(collect)
  total=$(printf '%s' "$rows" | grep -c . || true)
  {
    echo "# KB index"
    echo
    echo "Generated by \`scripts/kb.sh index\` (also runs after \`new\` and \`asked\`). Don't edit by hand."
    echo "$total entries. Search: \`scripts/kb.sh search <words>\`. Format and rules: [README.md](README.md)."
    for d in $DOMAINS; do
      echo
      echo "## $d"
      echo
      if ! printf '%s\n' "$rows" | grep -q "^$d	"; then echo "_No entries yet._"; continue; fi
      echo "| Question | Tags | Asked | Last asked |"
      echo "|---|---|---|---|"
      printf '%s\n' "$rows" | awk -F '\t' -v d="$d" -v k="$KB_NAME/" '
        $1 == d { q = $2; gsub(/\|/, "\\|", q); p = $6; sub("^" k, "", p)
                  printf "| [%s](%s) | %s | %s | %s |\n", q, p, $3, $4, $5 }' | sort -f
    done
  } > "$out"
  echo "${out#"$KB_BASE"/}: $total entries"
}

entry_question() { # <file>: the question from the front matter
  awk '/^question:/ { sub(/^question:[ \t]*"?/, ""); sub(/"[ \t]*$/, ""); gsub(/\\"/, "\""); print; exit }' "$1" 2>/dev/null
}

# commit [--hook]: commit ONLY kb/ (other staged or modified files are left alone),
# with a message built from the entries that changed. --hook: silent, never fails, JSON for the UI.
cmd_commit() {
  local hook=0 changes st f q kind add=0 upd=0 rep=0 del=0 n=0 subject body="" one="" verb
  [ "${1:-}" = "--hook" ] && { hook=1; set +e; }
  cd "$KB_BASE" || exit 0
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    [ $hook = 1 ] && exit 0; die "$KB_BASE is not a git repository"
  fi
  if [ -z "$(git status --porcelain -- "$KB_NAME")" ]; then
    [ $hook = 1 ] && exit 0; echo "Nothing to commit in $KB_NAME/."; return 0
  fi
  [ -f "$KB/INDEX.md" ] && cmd_index >/dev/null
  git add -A -- "$KB_NAME" || { [ $hook = 1 ] && exit 0; die "git add failed"; }
  changes=$(git diff --cached --name-status --no-renames -- "$KB_NAME" | grep -E "	$KB_NAME/[^/]+/[^/_][^/]*\.md$" || true)
  while IFS='	' read -r st f; do
    [ -n "$f" ] || continue
    case "$st" in
      A) kind=add; add=$((add + 1)) ;;
      D) kind=remove; del=$((del + 1)) ;;
      *) # only the ask counters and "Also asked as" lines changed → a repeat
         if git diff --cached -U0 -- "$f" | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) ' \
              | grep -qvE '^[+-](last_asked|times_asked|updated):|^\+- .*\([0-9]{4}-[0-9]{2}-[0-9]{2}\)$'; then
           kind=update; upd=$((upd + 1))
         else
           kind=repeat; rep=$((rep + 1))
         fi ;;
    esac
    n=$((n + 1))
    q=$(entry_question "$f"); [ -n "$q" ] || q=$(basename "$f" .md)
    case $kind in repeat) verb="log repeat of" ;; *) verb=$kind ;; esac
    one="kb($(basename "$(dirname "$f")")): $verb \"$q\""
    body="$body- $kind ${f#"$KB_NAME"/}: $q
"
  done <<EOF
$changes
EOF
  if [ $n -eq 0 ]; then
    subject="kb: update index and docs"
  elif [ $n -eq 1 ]; then
    subject=$one
  else
    subject="kb:"
    [ $add -gt 0 ] && subject="$subject $add new,"
    [ $upd -gt 0 ] && subject="$subject $upd updated,"
    [ $rep -gt 0 ] && subject="$subject $rep asked again,"
    [ $del -gt 0 ] && subject="$subject $del removed,"
    subject="${subject%,} (see body)"
  fi
  [ ${#subject} -le 72 ] || subject="$(printf '%s' "$subject" | cut -c1-69)..."
  body="${body}
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
  if git commit -q -m "$subject" -m "$body" -- "$KB_NAME"; then
    if [ $hook = 1 ]; then
      printf '{"systemMessage": "%s"}\n' "$(printf 'KB committed %s: %s' "$(git rev-parse --short HEAD)" "$subject" | sed 's/\\/\\\\/g; s/"/\\"/g')"
    else
      git log -1 --format='committed %h: %s'
    fi
  else
    [ $hook = 1 ] && exit 0; die "git commit failed"
  fi
  [ $hook = 1 ] && exit 0
  return 0
}

# UserPromptSubmit hook. Stdout becomes context for Claude. Never blocks the prompt.
cmd_hook() {
  set +e
  local in prompt words hits
  in=$(cat)
  if command -v jq >/dev/null 2>&1; then
    prompt=$(printf '%s' "$in" | jq -r '.prompt // empty' 2>/dev/null)
  else
    prompt=$(printf '%s' "$in" | plutil -extract prompt raw -o - - 2>/dev/null)
  fi
  [ -n "$prompt" ] || exit 0
  case "$prompt" in /*) exit 0 ;; esac
  words=$(printf '%s' "$prompt" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9 ' ' ' | awk '{$1=$1; print}')
  case "$words" in
    ""|done|continue|next|yes|no|y|n|ok|okay|thanks|"thank you"|stop|go|"go ahead"|"do it") exit 0 ;;
  esac
  hits=$(rank 3 "$prompt" | awk -F '\t' '{ split($2, r, "/"); if ($1 >= 3 && r[1] >= (r[2] < 2 ? r[2] : 2)) print }')
  if [ -n "$hits" ]; then
    echo "[KB lookup] Entries in kb/ that match this prompt (score, terms matched):"
    printf '%s\n' "$hits" | awk -F '\t' '{ printf "  %3d  %-5s %s  (%s)\n", $1, $2, $3, $4 }'
    echo "If this is a study question: read these first and answer from the one that fits (say so); fill gaps from model/kubernetes.io, then update the entry or run 'scripts/kb.sh asked <file> \"<wording>\"'. See CLAUDE.md."
  else
    echo "[KB lookup] No kb/ entry matches this prompt. If this is a study question: answer from model knowledge (check kubernetes.io when version-sensitive), then save it with 'scripts/kb.sh new <domain> \"<question>\" \"<tags>\"'. See CLAUDE.md."
  fi
  exit 0
}

case "${1:-}" in
  search) shift; cmd_search "$@" ;;
  show)   shift; cmd_show "$@" ;;
  new)    shift; cmd_new "$@" ;;
  asked)  shift; cmd_asked "$@" ;;
  list)   shift; cmd_list "$@" ;;
  index)  cmd_index ;;
  hook)   cmd_hook ;;
  commit) shift; cmd_commit "$@" ;;
  *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
