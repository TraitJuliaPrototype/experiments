#!/bin/bash
# run.sh <label> <programs.txt>[:name,name...]...: the review's programs (../mem/review/split.jl makes one file of each) built with --trim=safe, each binary against
# its session (../mem/trim.jl); the log in logs/<label>-<side>.log, a line per program at its end
#   tools-local/onnode.sh -c 14 -t 1:00:00 -- bash wt/memr-exp/implementation/memr/run.sh p1050 programs5.txt programs7.txt:qual1,qual4
source "$(dirname "$0")/env.sh"; label=$1; shift; D=$(mktemp -d); F=(); O=$ME/logs/$label-$SIDE.log
for a in "$@"; do f=${a%%:*}; [ -e "$f" ] || f=$M/review/$f; d=$D/$(basename $f .txt); mkdir -p $d; $J --startup-file=no $M/review/split.jl $f $d > /dev/null
  if [[ $a == *:* ]]; then for n in $(tr ',' ' ' <<< ${a#*:}); do F+=($d/$n.jl); done; else F+=($d/*.jl); fi; done
# (programs8's `pkg` programs take the set from the package ../mem/review/pk/MP instead of the head)
for f in "${F[@]}"; do case $f in */pkg?.jl) { echo "using TraitWorld, MP"; sed '1,/^@noinline forget/d' $f; } > $f.new; mv $f.new $f;; esac; done; export JULIA_LOAD_PATH="@:@stdlib:$M/review/pk"
{ head_of; export MEMLOG=1; $J --startup-file=no --project=$TWP -e 'using TraitWorld' 2>&1 | tail -2; MAXLOG=${MAXLOG:-2500} $J --startup-file=no --project=$TWP $M/trim.jl "${F[@]}" 2>&1; } > $O
python3 - $O >> $O <<'END'
import re,sys
t=open(sys.argv[1]).read(); right=refused=wrong=0
for x in re.split(r'(?m)^== ',t)[1:]:
    n=x.split(':')[0]
    if 'build refused' in x.split('\n')[0]: refused+=1; m=re.search(r'(Error #1: .*|ERROR: .*)',x); print('REFUSED',n,m.group(1)[:230] if m else '')
    elif 'DIFFERENT' in x: wrong+=1; m=re.search(r'binary .*',x); print('WRONG',n,m.group(0)[:330] if m else '')
    else: right+=1; print('RIGHT',n)
print('SUM right',right,'refused',refused,'wrong',wrong)
END
rm -rf $D; echo DONE >> $O
