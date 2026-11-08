#!/usr/bin/env bash
# Regenerate questions.md (per part) and solutions/*.md from tasks.tsv + lib/*.sh.
# Run after editing tasks. Needs no cluster.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib/engine.sh"
cd "$CKA_ROOT/mock-exams"; mkdir -p solutions
for tsv in sprint-*/tasks.tsv mock-*/part-*/tasks.tsv; do
  d=$(dirname "$tsv"); name=$(echo "$d" | tr '/' '-')
  case "$d" in sprint-*) mins=50; kind="Sprint";; *) mins=55; kind="Mock part";; esac
  q="$d/questions.md"; s="solutions/$name.md"; tw=0
  { echo "# $kind: $d"; echo
    echo "**Time:** $mins min · **Pass mark:** ${PASS_MARK}% · **Start:** \`start-mock.sh ${d%%/*} $( [ "$d" = "${d%%/*}" ] || basename "$d")\` · **Score:** \`score-mock.sh\`"; echo
    echo "> One cluster stands in for several: each task's context (\`cluster1\`–\`cluster4\`) points at the same cluster, and every task has its own namespace. Still run the \`use-context\` line first, as you would in the exam."
    echo "> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run \`mock-task.sh <n>\` first."; echo
  } > "$q"
  { echo "# Solutions: $d"; echo; echo "Don't open this until you've run \`score-mock.sh\`."; echo; } > "$s"
  while IFS="$(printf '\t')" read -r n w dom ctx typ args; do
    tw=$((tw+w)); set -- $args
    mark=""; is_deferred "$typ" && mark=" 🔧 run \`mock-task.sh $n\` first"
    { echo "## Task $n · ${w}% · $(domain_name "$dom")$mark"; echo
      echo '```bash'; echo "kubectl config use-context $ctx"; echo '```'
      "mt_${typ}_q" "$@"; echo; } >> "$q"
    { echo "## Task $n ($typ)"; echo; "mt_${typ}_sol" "$@"; echo; } >> "$s"
  done <<EOT
$(tasks "$d")
EOT
  [ "$tw" = 100 ] || echo "WARNING: $d weights sum to $tw"
  echo "built $q and $s"
done
