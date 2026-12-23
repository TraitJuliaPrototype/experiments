#!/bin/bash
# images loaded in several orders, against the same packages' source: images.sh <build>...    Log: logs/images-<build>.log
source "$(dirname "$0")/env.sh"
for b in "$@"; do (use $b; for p in $H/pkgs/*; do ln -sfn $p $DEP/pkgs/$(basename $p); done; L=$H/logs/images-$b.log; echo "# images.jl | $(head_ $b)" > $L
  $J --startup-file=no -e 'using SG, SJ, SK' > $DEP/out/img-pre 2>&1 || cat $DEP/out/img-pre >> $L
  for o in SM,SF,SG,SJ,SK SM,SF,SJ,SG,SK SM,SJ,SF,SG,SK SM,SF,SK,SJ,SG SM,SK,SG,SF,SJ SM,SJ,SK,SF,SG SM,SG,SF,SJ,SK SM,SF,SK,SG,SJ; do
    o2=$(echo $o | sed 's/,SF//; s/,S\([GK]\)/,SF,S\1/')   # a package's source needs its dependencies' before it
    timeout 300 $J --startup-file=no $H/prog/images.jl $o 2>/dev/null | sed 's/^/image  /' > $DEP/out/i1; timeout 300 $J --startup-file=no $H/prog/images.jl $o2 source > $DEP/out/i2.raw 2>&1; grep -E '^S[A-Z]' $DEP/out/i2.raw | sed 's/^/source /' > $DEP/out/i2
    a=$(tail -1 $DEP/out/i1 | cut -c26-); c=$(tail -1 $DEP/out/i2 | cut -c26-); [ -n "$a" ] && [ "$a" = "$c" ] && v=same || v=NOT-THE-SAME; echo "== $o: $v" >> $L; cat $DEP/out/i1 $DEP/out/i2 >> $L; [ -s $DEP/out/i2 ] || head -5 $DEP/out/i2.raw >> $L; done) & done; wait
