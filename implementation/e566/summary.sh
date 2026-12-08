#!/bin/bash
# E-566 / W-191: the sites of logs/sites-<name>.tsv (classify.jl) by package and file, then each site outside Base,
# then the sites in Base by the step in the packages' code that reaches them.
H=$(cd "$(dirname "$0")" && pwd)
for f in "$H"/logs/sites-*.tsv; do
  echo "== $(basename $f): $(wc -l < $f) sites"
  awk -F'\t' '{split($4,a,":"); n=split(a[1],p,"/"); print $3, p[n]}' $f | sort | uniq -c | sort -rn | head -20
  echo "-- outside Base"
  awk -F'\t' '$3!="Base" {n=split($4,p,"/"); print "  " $3 " " p[n] " | " substr($5,1,100) " | " substr($6,1,80)}' $f | sort | uniq -c
  echo "-- in Base, by the step in the packages' code"
  awk -F'\t' '$3=="Base" {print substr($7,1,150)}' $f | sort | uniq -c | sort -rn | head -15
done
