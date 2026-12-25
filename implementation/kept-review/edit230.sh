P=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd); export P LIMIT=170
one() { o=$(bash $P/run.sh edit230.jl $1 2>&1 | grep '^\['); echo "${o:-[$1] NO RESULT}"; }; export -f one
{ printf '%s\n' "1 -2 2" "2 -2 2 2" "3 -3 3"
  for a in 1 2 3 4 7 9; do for h in h1 h2 h3 h4 h7 h9 H2 H3 H4 H7 H9; do for b in 1 2 3 4 7 9; do echo "$a $h $b $a"; done; done; done
  for h in h2 h3 h4 h7 h9; do for g in h2 h3 h4 h7 h9; do for b in 1 2 4; do echo "1 $h $b $g 2 7"; done; done; done
} | xargs -d '\n' -P 14 -I{} bash -c 'one "{}"' | sort
