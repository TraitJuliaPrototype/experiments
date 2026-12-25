#!/bin/bash
# prompt.sh (part A): upstream's PR 64004 (the prompt hands a result over in a `Ref{Any}`), as built. Three pairs by turns, each after two runs
# that are not counted: the target session on `next` without and with it (base, stage); eleven inputs (../arch-judge/probes/repl-inputs.jl) and
# upstream's session (../arch/dossier/session-plain.jl) on v1.13.2 without and with it (plain, plain+).
# One log per session, logs/prompt-<session>.log. The bundled images of wt/price-plain's standard libraries are written by plain-images.sh.
#   [S="target inputs upstream"] tools-local/onnode.sh -c 8 -m 40G -t 2:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../arch/dossier; I=$H/../arch-judge/probes/repl-inputs.jl; N=${N:-3}
run() { ( export A=$1; source $H/common.sh; case $2 in target) S=$D/session-next.jl; W=$WORK ;; inputs) S=$I; W= ;; upstream) S=$D/session-plain.jl; W=$R/wt/price-tmp/work-plain ;; esac
  w=$TMPDIR/prompt/$1-$2; mkdir -p $w $R/wt/price-tmp/work-plain; [ -e $R/wt/price-tmp/work-plain/Manifest.toml ] || cp $R/wt/ux1-root/work-plain/*.{toml,csv} $R/wt/price-tmp/work-plain/
  [ "$W" ] && cp $W/*.csv $w/; cd $w; rm -f $3.trace
  python3 $D/prompt.py --log $3.txt --tsv $3.tsv --trace $3.trace $S -- $J ${W:+--project=$W} --banner=no --history-file=no --trace-compile=$3.trace --trace-compile-timing > /dev/null 2> $3.err ); }
for s in ${S:-target inputs upstream}; do case $s in target) a=base b=stage ;; *) a=plain b=plain+ ;; esac
  { for A in $a $b; do ( export A; source $H/common.sh; header ); done
  for x in $a $b; do for i in warm1 warm2; do run $x $s $i; done; done
  for i in $(seq 1 $N); do run $a $s $i; run $b $s $i; done
  echo "## $s"; python3 $H/pairs.py $a $b $N /p/projects/coen/julia-trait-bound/wt/price-tmp/prompt $s; cat /proc/loadavg; } > $H/logs/prompt-$s.log 2>&1; done
