#!/bin/bash
# The record-against-code oracle (W-195a, E-632) on a julia tree: each case of fixedset.txt in a process of its own
# (session.jl), under a time and a memory limit, with `JULIA_RECORD_SESSION=1` and the shadow log on. Then:
#   (a) sessions: the I1 lines of recordcode.jl (`record-a`: a dynamic call in the code at a row the record calls settled)
#   (b) checks: the shadow log's reader 4 lines in I1's direction (a call the build's verifier names that the record
#       does not), of every class; the other direction (`record-only`) counted per class.
#     bash record.sh <julia tree> <out dir> [case ...]      (oracles.sh runs it; J, LIB from there or below)
# Writes <out>/record/<case>.{log,rec,shadow}, <out>/record.fails, <out>/record.counts, <out>/record.txt.
set -u
H=$(cd "$(dirname "$0")" && pwd); EXP=$(cd "$H/../.." && pwd)
R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
T=$(cd "$R" && cd "$1" && pwd); OUT=$2; shift 2
J=$T/julia; LIB=${LIB:-$R/TraitWorld}   # (env.sh exports a J of its own)
mkdir -p $OUT/record; source "$H/envs.sh"
for e in odecore tables; do x=$(lib_is "$(env_for $e)") || { echo "$x" | tee $OUT/record.fails > $OUT/record.counts; exit 1; }; done
rec_one() {   # one line of the fixed set
  local case=$1 proj=$2 mode=$3 file=$4; shift 4
  local W=$OUT/record/tmp-$case; mkdir -p $W
  awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $W/t.csv
  local p
  case $proj in
    none) p="" ;; TraitWorld) p="--project=$LIB" ;; demo) p="--project=$R/experiments/implementation/w156/env_demo" ;;
    *) p="--project=$OUT/env/$proj" ;;
  esac
  local args=() a
  for a in "$file" "$@"; do a=${a//@EXP/$EXP}; a=${a//@ROOT/$R}; a=${a//@TMP/$W}; args+=("$a"); done
  rm -f $OUT/record/$case.rec $OUT/record/$case.shadow
  local s=$(date +%s) rc
  (cd $W && JULIA_RECORD_SESSION=1 JULIA_RECORD_SHADOW=$OUT/record/$case.shadow ORACLE_RECORD_LOG=$OUT/record/$case.rec \
     bash $H/lim.sh ${TL_RECORD:-1800} ${ML_RECORD:-32} -- nice -n 10 $J -t1 --startup-file=no $p $H/session.jl $case $mode "${args[@]}" \
     > $OUT/record/$case.log 2>&1); rc=$?
  echo "$case exit $rc $(( $(date +%s) - s )) s $(grep '^LIMIT: killed' $OUT/record/$case.log | sed 's/^LIMIT: //')"
}
export -f rec_one; export OUT LIB J R EXP H
if [ $# -gt 0 ]; then
  for c in "$@"; do grep -E "^$c " $H/fixedset.txt; done
else
  grep -vE '^\s*(#|$)' $H/fixedset.txt
fi | xargs -P ${PARREC:-3} -L 1 bash -c 'rec_one "$@"' _ > $OUT/record.txt
sort -o $OUT/record.txt $OUT/record.txt
python3 -I - "$OUT" <<'EOF'
import sys, os, re, collections
out = sys.argv[1]; d = os.path.join(out, 'record')
fails = []; counts = []; tot = collections.Counter(); r4 = collections.Counter(); ronly = collections.Counter()
runs = {}
for l in open(os.path.join(out, 'record.txt')):
    f = l.split()
    runs[f[0]] = l.strip()
for case in sorted(runs):
    run = runs[case]
    rc = run.split()[2]
    rec = os.path.join(d, case + '.rec'); sh = os.path.join(d, case + '.shadow')
    got = None
    if os.path.exists(rec):
        for l in open(rec, errors='replace'):
            x = l.rstrip('\n').split('\t')
            if x[0] == 'record-a' and x[2] == 'I1':
                # record-a case I1 class method instance pc why stmt rows extra
                fails.append('a %s %s %s pc %s: %s | %s | rows %s | %s | %s' % (case, x[3], x[4], x[6], x[7], x[8], x[9], x[10], x[5]))
            elif x[0] == 'record-a-error':
                fails.append('a %s the oracle failed at %s: %s' % (case, x[2], x[3]))
            elif x[0] == 'record-a-counts':
                got = dict(kv.split('=') for kv in x[2].split('; ') if '=' in kv)
    if got is None:
        fails.append('case %s: no scan (%s)' % (case, run))
        got = {}
    for k, v in got.items():
        tot[k] += int(v)
    nb = 0
    if os.path.exists(sh):
        for l in open(sh, errors='replace'):
            x = l.rstrip('\n').split('\t')
            if x[0] == 'reader4' and len(x) > 4 and x[3] == 'I1':
                # reader4 id what I1 why frame pc callee class file:line desc entry
                fails.append('b %s %s %s %s at %s in %s pc %s: %s | %s' % (case, x[2], x[8] if len(x) > 8 else '?', x[7] if len(x) > 7 else '?', x[9] if len(x) > 9 else '?', x[5], x[6], x[4], (x[10] if len(x) > 10 else '')[:200]))
                nb += 1
            elif x[0] == 'reader4' and len(x) > 4 and x[3] == 'record-only':
                ronly['%s: %s' % (x[2], x[4])] += 1
            elif x[0] == 'reader4-check':
                kv = x[4:]
                for i in range(0, len(kv) - 1, 2):
                    try: r4[kv[i]] += int(kv[i + 1])
                    except ValueError: pass
                r4['checks'] += 1
    counts.append('%s: %s; a: %s read, %s in I1; b: %s in I1' % (case, ' '.join(run.split()[1:]), got.get('read', '?'),
                  sum(int(v) for k, v in got.items() if k.startswith('I1')), nb))
with open(os.path.join(out, 'record.fails'), 'w') as fo:
    for l in fails: fo.write(l + '\n')
with open(os.path.join(out, 'record.counts'), 'w') as fo:
    fo.write('cases %d; (a) %s; (b) reader 4: %s; record only by class: %s\n' % (len(runs),
             ', '.join('%s %d' % kv for kv in sorted(tot.items())),
             ', '.join('%s %d' % kv for kv in sorted(r4.items()) if kv[0] in ('checks', 'verifier', 'record', 'both', 'verifier-only', 'record-only')),
             ', '.join('%s %d' % kv for kv in sorted(ronly.items()))))
    for l in counts: fo.write('  ' + l + '\n')
EOF
