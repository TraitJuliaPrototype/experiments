# m440-review (E-865): one case of cases.jl in this process.      singles.jl <case>
include("cases.jl")
macro show_(n, v, w); esc(quote let v = $v, w = $w; println("  ", $n, " = ", v, isequal(string(v), string(w)) ? "   right" : "   WRONG, wanted $(w)"); flush(stdout) end end) end
Core.eval(Main, Meta.parseall(PRE)); println("== ", ARGS[1]); include_string(Main, CASES[ARGS[1]])
