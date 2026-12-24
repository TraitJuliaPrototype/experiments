# the cases two logs judge differently.   d.sh <a.tsv> <b.tsv>
join -t$'\t' -j1 <(grep -P '^\S+:' $1 | cut -f1,3,4 | sort -t$'\t' -k1,1) <(grep -P '^\S+:' $2 | cut -f1,3,4,6 | sort -t$'\t' -k1,1) | awk -F'\t' '$2!=$4 || $3!=$5' | cut -c1-${W:-420}
