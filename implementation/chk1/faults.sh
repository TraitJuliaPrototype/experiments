#!/bin/bash
# the readings of a check's log that do not pass, with their faults, the stand-ins' names shortened.   faults.sh <log>
awk -F'\t' '/^V/{if($3!="pass")print "V " $2 " " $3 " " $4 " " $5} /^F/{print "   F " $2 " " $3 " " $4}' $1 | sed -E 's/TraitWorld\.StandIns\.Opaque_([0-9]+)_under_([A-Za-z]{1,14})[A-Za-z0-9]*/S\1_\2/g; s/TraitWorld\.Opaque\{([0-9]+)\}/S\1/g; s/Main\.Trait[A-Za-z]+\.//g' | cut -c1-${W:-330}
