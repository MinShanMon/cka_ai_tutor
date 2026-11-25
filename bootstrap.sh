#!/usr/bin/env bash
# cka-tutor bootstrap: detect environment, print cluster facts, apply exam shell setup,
# start the session timer (sandbox). Target: < 2 minutes.
#   ./bootstrap.sh            normal start of a session
#   ./bootstrap.sh --no-exec  do not drop into a fresh shell at the end
#   ./bootstrap.sh --install-rc  (Mac) also add the shell setup to ~/.zshrc / ~/.bashrc
set -euo pipefail
cd "$(dirname "$0")"
source scripts/lib.sh

NO_EXEC=0; INSTALL_RC=0
for a in "$@"; do case "$a" in --no-exec) NO_EXEC=1;; --install-rc) INSTALL_RC=1;; -h|--help) sed -n '2,7p' "$0"; exit 0;; esac; done
T0=$(date +%s)

ENV=$(detect_env)
if [ "$ENV" = "local-mac" ] && [ -z "${KUBECONFIG:-}" ] && [ -f "$HOME/.kube/cka-lab" ]; then
  export KUBECONFIG="$HOME/.kube/cka-lab"
  warn "KUBECONFIG was not set; using ~/.kube/cka-lab for this run (export it in your shell, see below)"
fi
need kubectl "Install kubectl first (Mac: brew install kubectl)."
kubectl get --raw=/readyz --request-timeout=10s >/dev/null 2>&1 || \
  die "cannot reach the cluster with the current kubeconfig/context. Locally: export KUBECONFIG=~/.kube/cka-lab (or run local-lab/up.sh)."

# ---- new session state ----
if [ -s "$CKA_SESSION/start" ]; then
  mkdir -p "$CKA_STATE/history"; mv "$CKA_SESSION" "$CKA_STATE/history/$(cat "$CKA_SESSION/start")"; mkdir -p "$CKA_SESSION"
fi
echo "$ENV" > "$CKA_STATE/env"
date +%s > "$CKA_SESSION/start"
touch "$CKA_SESSION/attempted" "$CKA_SESSION/results"

# ---- facts ----
CP=$(control_plane_node); WORKERS=$(worker_nodes | tr '\n' ' ')
echo
printf '%s%s%s\n' "$C_BLD" "cka-tutor environment" "$C_OFF"
printf '  %-18s %s\n' "environment:" "$ENV" "host:" "$(hostname) ($(uname -s) $(uname -m) -> $(cka_arch))"
printf '  %-18s %s\n' "kubectl client:" "$(kubectl version --client 2>/dev/null | sed -n 's/^Client Version: //p')"
printf '  %-18s %s\n' "kubernetes server:" "v$(server_version)  (exam: v$K8S_EXAM_MINOR)"
printf '  %-18s %s\n' "context:" "$(kubectl config current-context)" "all contexts:" "$(kubectl config get-contexts -o name | tr '\n' ' ')"
printf '  %-18s %s\n' "control plane:" "${CP:-<none found>}" "workers:" "${WORKERS:-<none>}"
echo
kubectl get nodes -o custom-columns='NODE:.metadata.name,STATUS:.status.conditions[?(@.type=="Ready")].status,ROLES:.metadata.labels.node-role\.kubernetes\.io/control-plane,VERSION:.status.nodeInfo.kubeletVersion,ARCH:.status.nodeInfo.architecture,RUNTIME:.status.nodeInfo.containerRuntimeVersion' | sed 's/^/  /'
echo
case "$(server_minor)" in
  "${K8S_EXAM_MINOR#1.}") ;;
  *) warn "cluster minor version differs from the exam (v$K8S_EXAM_MINOR). Labs still work; API details may differ slightly." ;;
esac
[ -n "$CP" ] || warn "no node labelled node-role.kubernetes.io/control-plane; node labs will not work"
[ "$(worker_count)" -ge 1 ] || warn "no worker nodes; scheduling labs will run on the control plane"

# ---- node access check (needed by kubelet/static-pod/etcd/upgrade labs) ----
for n in $CP $WORKERS; do
  if nexec "$n" true >/dev/null 2>&1; then printf '  node access %-14s ok\n' "$n"
  else printf '  node access %-14s %sFAILED%s (node labs on this node will not work)\n' "$n" "$C_RED" "$C_OFF"; fi
done
echo

# ---- shell setup (exam-like) ----
RC="$CKA_STATE/shellrc"
cat > "$RC" <<RCEOF
# cka-tutor shell setup (bash + zsh)
export CKA_ROOT="$CKA_ROOT"
export PATH="\$HOME/.local/bin:\$CKA_ROOT/scripts:\$PATH"
# Same as the exam hosts: only alias k + completion are preset.
# \$do, \$now and vim settings are NOT preset: type them yourself, like on exam day
# (see docs/exam-day-tactics.md "First 2 minutes").
alias k=kubectl
if [ -n "\${BASH_VERSION:-}" ]; then
  source <(kubectl completion bash) 2>/dev/null
  complete -o default -F __start_kubectl k
elif [ -n "\${ZSH_VERSION:-}" ]; then
  autoload -Uz compinit 2>/dev/null && compinit -i 2>/dev/null
  source <(kubectl completion zsh) 2>/dev/null
  compdef k=kubectl 2>/dev/null
  setopt SH_WORD_SPLIT   # so "\$do" splits into words like in bash (exam uses bash)
fi
RCEOF
[ "$ENV" = "local-mac" ] && [ -f "$HOME/.kube/cka-lab" ] && echo 'export KUBECONFIG="$HOME/.kube/cka-lab"' >> "$RC"

add_line() { # file line
  touch "$1"; grep -qF "$2" "$1" || printf '\n%s\n' "$2" >> "$1"
}
if [ "$ENV" != "local-mac" ] || [ "$INSTALL_RC" = 1 ]; then
  add_line "$HOME/.bashrc" "[ -f \"$RC\" ] && source \"$RC\"  # cka-tutor"
  [ "$ENV" = "local-mac" ] && add_line "$HOME/.zshrc" "[ -f \"$RC\" ] && source \"$RC\"  # cka-tutor"
  info "shell setup installed: alias k + completion (exam-like; set \$do, \$now, vim yourself)"
else
  info "Mac: shell setup written to $RC (not added to your dotfiles)."
  echo "     Load it now:      source $RC"
  echo "     Or permanently:   ./bootstrap.sh --install-rc"
fi

cat <<'TIPS'
  Exam-like shell: only `k` + completion are preset. Type your own setup, as on exam day:
    export do="--dry-run=client -o yaml"
    export now="--force --grace-period=0"
    echo 'set ts=2 sw=2 sts=2 et ai' >> ~/.vimrc
TIPS
echo

# ---- timer ----
if [ "$ENV" = "sandbox" ]; then
  scripts/timer.sh start --label sandbox --warn "45 55" --end 60 || warn "timer did not start"
else
  info "local mode: no session timer (start one with: scripts/timer.sh start --warn \"45 55\" --end 60)"
fi

echo
info "bootstrap finished in $(( $(date +%s) - T0 ))s"
cat <<TXT

  Next:
    run-session.sh 01            # start session pack 01 (see sessions/)
    run-lab.sh 05 01             # or a single lab: module 05, lab 01
    verify-lab.sh 05 01          # check your work      hint.sh 05 01 1   # hint level 1..3
    end-session.sh               # summary for tutor/progress.md (do this before minute 55!)
TXT
if [ "$ENV" != "local-mac" ] && [ "$NO_EXEC" = 0 ] && [ -t 0 ] && [ -t 1 ]; then
  echo; info "starting a new shell with the setup loaded (exit returns to the old one)"
  exec bash -i
fi
