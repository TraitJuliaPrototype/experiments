#!/bin/bash
# part 1 (finding 1044): what the ends at REPL's load cost a user. In three settings (v1.13.2, product, `all`): sessions at a real prompt, and at their end the
# compiler's code that the session made (probes/newcode.jl); what was compiled of the compiler (--trace-compile); a package with its own interpreter.   logs/repl-<label>.log
#   ARMS="plain base" tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../arch/dossier; L=$H/logs/repl-$1.log
one() { ( export A=$1; F=$2; s=$3; source $H/common.sh; P=; w=$TMPDIR/repl-$1-${F:+all}-$s; mkdir -p $w; cd $w
  case $s in reflect) S=$H/probes/session-reflect.jl ;; upstream) S=$D/session-plain.jl; upstream; P=--project=$UP; cp $UP/*.csv . ;; target) S=$D/session-next.jl; P=--project=$WORK; cp $WORK/*.csv . ;; esac
  { cat $S; echo "#-- the code"; echo "include(\"$H/probes/newcode.jl\")"; } > s.jl
  for i in 1 2; do rm -f tr; python3 $D/prompt.py --log out.txt --tsv out.tsv --trace tr s.jl -- $J $F $P --banner=no --history-file=no --trace-compile=tr --trace-compile-timing > /dev/null 2> err; done
  echo "== $s, $A ${F:-product}"; header; grep -a "^CODE\|^NAME" out.txt | tr -d '\r'; awk -F'\t' '{print "INPUT\t" $1 "\t" $2 "\t" $3 "\t" $4}' out.tsv
  echo "COMPILED	$(grep -c 'precompile(' tr) instances, of the compiler's own functions $(grep 'precompile(' tr | grep -c 'typeof(Base.Compiler\.\|typeof(Compiler\.\|typeof(Core.Compiler\.')"; grep 'precompile(' tr | grep 'Compiler\.' | cut -c1-260 | head -40 ) }
{ for a in ${ARMS:-plain base}; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; for s in ${SESSIONS:-reflect upstream target}; do [ $a = plain ] && [ $s = target ] && continue; one $a "$f" $s; done
  ( export A=$a; source $H/common.sh; echo "== own interpreter, $a ${f:-product}"; header; for w in "" "using REPL;"; do echo "-- $w"; rm -f $TMPDIR/oi; $J $f --trace-compile=$TMPDIR/oi --trace-compile-timing -e "$w include(\"$H/probes/ownint.jl\")" 2>&1
     echo "COMPILED	$(grep -c 'precompile(' $TMPDIR/oi) instances, $(grep 'precompile(' $TMPDIR/oi | sed 's/^#= *\([0-9.]*\) ms.*/\1/' | awk '{s += $1} END {print s}') ms"; done ); done; done; } > $L 2>&1; cut -c1-220 $L | grep -v "^INPUT\|^#=" 
