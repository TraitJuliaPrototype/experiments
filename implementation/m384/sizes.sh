#!/bin/bash
# Images with no check, two trees: Julia's own (the system image, the standard library's package images), file by file.
#     bash sizes.sh <julia tree A> <julia tree B>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); A=$(cd "$1" && pwd); B=$(cd "$2" && pwd)
ls_() { (cd $1/usr && find lib/julia/sys.so share/julia/compiled -type f \( -name '*.so' -o -name '*.ji' \) -printf '%s %p\n' | sed -E 's#_[A-Za-z0-9]+\.(so|ji)$#.\1#' | sort -k2,2 -k1,1n); }
{ echo "$(date -Is), $(git -C $A rev-parse --short=10 HEAD) and $(git -C $B rev-parse --short=10 HEAD)"; echo "files: $(ls_ $A | wc -l) and $(ls_ $B | wc -l); bytes: $(ls_ $A | awk '{s+=$1} END {print s}') and $(ls_ $B | awk '{s+=$1} END {print s}')"
  echo "files whose size differs:"; diff <(ls_ $A) <(ls_ $B) | grep '^[<>]' | head -40; } > $H/logs/sizes.log
