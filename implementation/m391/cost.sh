#!/bin/bash
# m391 (E-849): prog/cost.jl, builds in turn, N rounds; then the median and the spread of each row.   [BUILDS="next fix" N=11] cost.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# cost | $(date -Is) $(hostname) load $(cut -d' ' -f1-2 /proc/loadavg) | N=${N:-11}, milliseconds" > $log; T=$(mktemp -p $R/wt/m391-depot)
for b in ${BUILDS:-next fix}; do warm $b; echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log; done
for k in $(seq ${N:-11}); do for b in $( [ $((k % 2)) = 1 ] && echo ${BUILDS:-next fix} || echo ${BUILDS:-next fix} | tac -s" " | tr "\n" " "); do env $(envof $b) $(tree $b)/julia -t 1,0 --startup-file=no $H/prog/cost.jl | sed "s/^/$b $k /"; done; done > $T
python3 - $T >> $log <<'PY'
import sys, re, statistics as st, collections
d = collections.OrderedDict()
for l in open(sys.argv[1]):
    m = re.match(r'(\w+) \d+ cost: (.*?)\s+([\d.]+)$', l)
    if m: d.setdefault(m[2], collections.OrderedDict()).setdefault(m[1], []).append(float(m[3]))
for w, r in d.items():
    base = st.median(next(iter(r.values())))
    print(f"{w:36}", '  '.join(f"{b} {st.median(v):8.1f} [{min(v):.1f}, {max(v):.1f}]" for b, v in r.items()), ' '.join(f"{100*(st.median(v)/base-1):+.1f} %" for v in list(r.values())[1:]))
PY
sed 's/^/# /' $T >> $log; rm -f $T; grep -v "^# \(next\|fix\) [0-9]" $log
