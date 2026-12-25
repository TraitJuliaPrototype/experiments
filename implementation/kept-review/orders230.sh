# every order of three questions, in a process of its own, never touching the switch; then orders with it
P=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd); export P LIMIT=150
one() { o=$(bash $P/run.sh trace230.jl $1 2>&1 | grep '^== ' | sed 's/ Any\[/ [/' | tr '\n' ' '); echo "[$1] $o"; }; export -f one
{ for a in 1 2 3 4 7 9; do for b in 1 2 3 4 7 9; do for c in 1 2 3 4 7 9; do echo "$a $b $c"; done; done; done
  printf '%s\n' "-1 -1 1 1 -2 2 1" "-2 2 1" "-1 -2 2 1" "-1 1 1 -2 2 1" "1 1 -2 2 1" "1 -2 2 1" "2 x 2 1" "1 x 2 1" "1 1 x 2 1" "1 x 1 x 2 1" "-1 1 -2 2 1" "-1 1 2 1" "1 -2 1" "1 x 2 2 2" "2 x 2 2 2" "-2 -2 2 2" "-2 2 -2 2 2" "2 -2 2 2"
} | xargs -d '\n' -P 14 -I{} bash -c 'one "{}"' | sort
