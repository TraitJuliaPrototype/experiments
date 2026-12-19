#!/bin/bash
# FT-A3 (b), E-600: the shadow logs' counts by reader, direction and class.
#     bash summarize.sh logs/shadow-*.log
awk -F'\t' '
$1=="reader4-check" { w=$3; for (i=5;i<NF;i+=2) { k=$i; v=$(i+1); if (k ~ /^(verifier|record|both|verifier-only|record-only|records|rows|missing|inline|both-read|typed|args|targets|model-bytes)$/) S[w" "k]+=v }; S[w" checks"]++ }
$1=="reader4" { C["reader 4 " $3 " " $4 " | " $5]++ }
$1=="reader1" { C["reader 1 " $2 " | " $3]++ }
$1=="reader5-check" { S["reader5 hook"]+=$4; S["reader5 replayed"]+=$6; S["reader5 both"]+=$8; S["reader5 checks"]++ }
$1=="reader5" { C["reader 5 " $3]++ }
$1=="reader12-entry" { S["reader12 walk"]+=$4; S["reader12 record"]+=$6; S["reader12 both"]+=$8; S["reader12 causes alike"]+=$10; S["reader12 classes alike"]+=$12; S["reader12 kinds alike"]+=$14; S["reader12 entries"]++; if ($NF=="alike") S["reader12 result causes alike"]++ }
$1=="reader12" && ($3=="walk-only" || $3=="record-only") { C["reader 12 " $3 " | " $6 " " $7]++ }
$1=="reader12" && $3=="cause differs" { C["reader 12 cause differs"]++ }
$1=="reader12" && $3=="result cause differs" { C["reader 12 result cause differs"]++ }
END { for (k in S) printf "%-40s %d\n", k, S[k] | "sort"; close("sort"); print "--"; for (k in C) printf "%-90s %d\n", k, C[k] | "sort" }
' "$@"
