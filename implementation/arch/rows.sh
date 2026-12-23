#!/bin/bash
# E-936: every row of rows.jl, both versions, both sides, a process each.
#     tools-local/onnode.sh -c 32 -m 160G -t 1:00:00 -- bash wt/arch-exp/implementation/arch/rows.sh <label> [rows…]
D=$(cd "$(dirname "$0")" && pwd); label=$1; shift
for s in on off; do SETTING=$s bash -c "source $D/common.sh; \$J --project=\$LIB -e 'using TraitWorld'"; done      # (the library's images first)
O=$D/tmp-$label; mkdir -p $O; cd $D
rows=${@:-$(python3 -I -c "import re;s=open('rows.jl').read();print(*[m[1] or m[0] for m in re.findall(r'^\((?:file = \"(\w+)\"|id = \"(\w+)\")',s,re.M)])")}
for r in $rows; do for v in bad good; do echo "$r $v engine on"; echo "$r $v other off"; echo "$r $v members on"; done; done |
  xargs -P ${JOBS:-28} -L1 bash -c 'export SETTING=$3; source '$D'/common.sh; f='$O'/$0-$1-$2; grep -q "^DONE" $f 2>/dev/null || timeout 900 $J --project=$LIB rowrun.jl $0 $1 $2 > $f 2>&1'
source common.sh; { header; for f in $O/*; do echo "=== $(basename $f)"; grep -a -E '^(R|OK|DONE)	' $f; grep -q '^DONE' $f || { echo "NOTDONE $(basename $f)"; tail -n 12 $f | cut -c1-300; }; done; } > logs/rows-$label.log
grep -c '^DONE' logs/rows-$label.log; grep '^NOTDONE' logs/rows-$label.log
