A=$1; source /p/projects/coen/julia-trait-bound/wt/ends-exp/implementation/ends/common.sh; cd $H/../gates
for g in n302_no_ends_with_a_relation n303_no_ends_across_images n304_failed_check_passes; do { header; time timeout 900 $J $g.jl; echo "exit $?"; } > $H/logs/gate-${g%%_*}-$A.log 2>&1; echo "== $g"; cut -c1-260 $H/logs/gate-${g%%_*}-$A.log | tail -${N:-40}; done
