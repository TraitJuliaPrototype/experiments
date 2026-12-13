#!/bin/bash
# Every probe of the review on the final packages, one job: R1-R6 (run.sh), R7, R8-R10, R11, R12.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> <label> [julia tree]
H=$(cd "$(dirname "$0")" && pwd)
bash $H/run.sh $1 ${2:-} > /dev/null; bash $H/run7.sh $1 ${2:-} > /dev/null; bash $H/run8.sh $1 ${2:-} > /dev/null
bash $H/run11.sh $1 ${2:-} > /dev/null; bash $H/run12.sh $1 ${2:-} > /dev/null
cat $H/logs/probes-$1.txt $H/logs/probes7-$1.txt $H/logs/probes8-$1.txt $H/logs/probes11-$1.txt $H/logs/probes12-$1.txt | grep -E "^(R[0-9]+|#)" > $H/logs/summary-$1.txt
cat $H/logs/summary-$1.txt
