#!/usr/bin/env bash
# Session timer that prints warnings into your terminal.
#   timer.sh start [--label L] [--warn "45 55"] [--end 60] [--from EPOCH]
#   timer.sh status | stop
# bootstrap starts it in sandbox mode (warn at 45 and 55 min). start-mock.sh uses it for mocks.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
PIDF="$CKA_STATE/timer.pid"; INFO="$CKA_STATE/timer.info"

stop_timer() {
  if [ -s "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then kill "$(cat "$PIDF")" 2>/dev/null || true; fi
  rm -f "$PIDF"
}

cmd="${1:-status}"; shift || true
case "$cmd" in
  start)
    label=session; warns="45 55"; end=60; from=$(date +%s)
    while [ $# -gt 0 ]; do case "$1" in
      --label) label="$2"; shift 2;; --warn) warns="$2"; shift 2;; --end) end="$2"; shift 2;;
      --from) from="$2"; shift 2;; *) die "unknown option $1";; esac; done
    stop_timer
    tty_dev=$(tty 2>/dev/null || true)
    case "$tty_dev" in /dev/*) ;; *) tty_dev=/dev/tty;; esac
    echo "$label $from $end $warns" > "$INFO"
    nohup "$0" _run "$tty_dev" "$label" "$from" "$end" "$warns" >/dev/null 2>&1 </dev/null &
    echo $! > "$PIDF"
    info "timer started: $label, ${end} min, warnings at: $warns min"
    ;;
  _run)
    tty_dev="$1" label="$2" from="$3" end="$4" warns="$5"
    say() { printf '\a\n\033[1;33m*** [%s timer] %s ***\033[0m\n' "$label" "$1" > "$tty_dev" 2>/dev/null || true; }
    for w in $warns $end; do
      target=$((from + w*60)); now=$(date +%s)
      [ "$target" -gt "$now" ] && sleep $((target - now))
      left=$((end - w))
      if [ "$w" = "$end" ]; then say "TIME IS UP ($end min). Stop and run: end-session.sh / score-mock.sh"
      elif [ "$label" = sandbox ]; then
        if [ "$left" -le 5 ]; then say "$left min left before the sandbox is wiped! Run end-session.sh and COPY the summary NOW"
        else say "$left min left. Finish this lab, then run end-session.sh"; fi
      else say "$w min elapsed, $left min left"; fi
    done
    rm -f "$PIDF"
    ;;
  status)
    if [ -s "$INFO" ] && [ -s "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
      read -r label from end _ < "$INFO"
      el=$(( ($(date +%s) - from) / 60 )); echo "$label timer: ${el} min elapsed, $((end - el)) min left"
    else echo "no timer running"; fi
    ;;
  stop) stop_timer; info "timer stopped" ;;
  *) die "usage: timer.sh start|status|stop" ;;
esac
