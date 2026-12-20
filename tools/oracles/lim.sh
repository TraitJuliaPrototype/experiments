#!/bin/bash
# A run under a time and a memory limit (W-195a): the command runs in a session of its own; every 2 s the summed
# resident memory of that session's processes is read; at either limit the whole session is killed.
#     lim.sh <seconds> <GB> -- command [args...]
# Exit status: the command's; 124 at the time limit, 125 at the memory limit, each with a last line on stderr
# `LIMIT: killed at the time limit (<s> s)` or `LIMIT: killed at the memory limit (<GB> GB, <peak> MB)`.
# The peak (MB) is written on stderr as `LIMIT: peak <MB> MB, <s> s` when the command ends by itself.
set -u
S=$1; G=$2; shift 2; [ "${1:-}" = -- ] && shift
setsid "$@" &
pid=$!
t0=$(date +%s); peak=0; why=
lim=$(( G * 1024 * 1024 ))   # KB
while kill -0 $pid 2>/dev/null; do
  sleep 2
  rss=$(ps -o rss= --sid $pid 2>/dev/null | awk '{s += $1} END {print s + 0}')
  [ "$rss" -gt "$peak" ] && peak=$rss
  now=$(date +%s)
  if [ $(( now - t0 )) -ge "$S" ]; then why=time; break; fi
  if [ "$rss" -ge "$lim" ]; then why=memory; break; fi
done
if [ -n "$why" ]; then
  kill -TERM -- -$pid 2>/dev/null; sleep 5; kill -KILL -- -$pid 2>/dev/null
  wait $pid 2>/dev/null
  if [ $why = time ]; then echo "LIMIT: killed at the time limit ($S s)" >&2; exit 124; fi
  echo "LIMIT: killed at the memory limit ($G GB, $(( peak / 1024 )) MB)" >&2; exit 125
fi
wait $pid; rc=$?
echo "LIMIT: peak $(( peak / 1024 )) MB, $(( $(date +%s) - t0 )) s" >&2
exit $rc
