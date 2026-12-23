#!/bin/bash
# m391 (E-847), plain Julia, no trait: SIGINT with `exit_on_sigint` (a precompile worker's setting) while the process holds a state half
#   done: does it end, and what does its exit hook see?  prog/exittop.jl, K times a build.   [K=12 BUILDS="vanilla next fix"] exithook.sh <log>
. "$(dirname "$0")/lib.sh"; T=$H/prog/exittop.jl
echo "# exithook | $(date -Is) $(hostname)" >> $H/logs/$1.log
for b in ${BUILDS:-vanilla next fix}; do seq ${K:-12} | xargs -P 6 -I{} bash -c "o=\$(timeout -k 5 40 $(tree $b)/julia --startup-file=no $T 2>/dev/null); echo \"$b $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)'): \${o:-does not end in 40 s}\"" | sort | uniq -c; done | tee -a $H/logs/$1.log
