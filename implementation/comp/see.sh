#!/bin/bash
# see.sh <label> <package> : the entries that do not pass and their first faults, short, from check.sh's log
awk -v p="$2" -F'\t' '{b=b $0 "\n"} /^MODULE\t|^LOADERROR/{if($2==p)printf "%s",b; b=""}' "$(dirname "$0")/logs/check-$1.log" | grep -a "^V\|^   F\|^MODULE\|^LOAD" \
 | sed -E 's/TraitWorld\.StandIns\.//g; s/Opaque_([0-9]+)_under_/O\1_/g; s/Uncertain\.//g; s/a type no stand-in stands under: its arm cannot be read/NO-STANDIN/; s/no method for some type under the bound/NOMETH-SOME/' \
 | awk -v n=${N:-3} '/^V/{c=0} /^   F/{c++; if(c>n) next} {print}' | cut -c1-${CUT:-230}
