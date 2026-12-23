#!/bin/bash
# the shortest examples of each kind in a log of model.sh: show.sh <log> [n]
sed -n '/# sums/,$p' $1; for k in "subset, not ordered" "subset, the other way" "tie, not ordered" "tie, the other way" "both ways" "RAISED" "tie, neither narrower, ordered" "chain CIRCLE" "chain not transitive"; do echo "=== $k"; awk -v k="== $k" '/^model/{p=0} /^#/{p=0} /^==/{p=($0==k)} p&&!/^==/' $1 | sort -u | awk '{print length($0)" "$0}' | sort -n | cut -d' ' -f2- | head -${2:-10}; done
