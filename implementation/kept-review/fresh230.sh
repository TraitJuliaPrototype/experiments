# the answer in a process that asks nothing before: after each edit used in edit230.sh, or two
P=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd); export P LIMIT=170
one() { o=$(bash $P/run.sh edit230.jl $1 2>&1 | grep '^\['); echo "${o:-[$1] NO RESULT}"; }; export -f one
{ for b in 1 2 3 4 7 9; do echo "$b"; for h in h1 h2 h3 h4 h7 h9 H2 H3 H4 H7 H9; do echo "$h $b"; done; done; for h in h2 h3 h4 h7 h9; do for g in h2 h3 h4 h7 h9; do echo "$h $g 2"; done; done; } | xargs -d '\n' -P 14 -I{} bash -c 'one "{}"' | sort
