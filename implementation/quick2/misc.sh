#!/bin/bash
# misc.sh: misc.jl trimmed and quick, each run the same way: output, error output and exit code side by side; and `loose`, which is not fully typed
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; W=$R/wt/quick2-tmp/m; rm -rf $W; mkdir -p $W; cd $W; hostname; date -Is
$H/j.sh -e "include(\"$H/misc.jl\"); make_executable(main, \"$W/trim\"); make_executable(main, \"$W/quick\"; quick = true); make_executable(loose, \"$W/loose\"; quick = true); try make_executable(loose, \"$W/loose2\") catch e; println(first(sprint(showerror, e), 300)) end" 2>&1
one() { ./$1 "${@:2}" > $1.out 2> $1.err; echo "exit $?" >> $1.out; }
run() { one trim "$@"; one quick "$@"; sed -i 's/^trim /quick /' trim.out; if cmp -s trim.out quick.out && cmp -s trim.err quick.err; then echo "equal   ($*): $(cat quick.out quick.err | tr '\n' '|' | cut -c1-200)"; else echo "differs ($*):"; for p in trim quick; do echo "   $p: $(cat $p.out $p.err | tr '\n' '|' | cut -c1-300)"; done; fi; }
run; run args "a b" "it's" '"q"' '$HOME' --version -e '' '*'; for k in code exit show atexit program error key domain parse own text bounds; do run $k; done
for p in trim quick; do echo "--- JULIA_BACKTRACE=1 $p"; JULIA_BACKTRACE=1 ./$p error 2>&1 | head -5 | cut -c1-160; done
echo "--- loose"; echo abc | ./loose; echo "exit $?"
