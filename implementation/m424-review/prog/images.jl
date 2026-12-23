# m424-review (E-820): callers in a package's image, the membership later.    images.jl <session|before|after|ended> <function>
using TraitWorld
k, n = ARGS; k == "before" && @eval using RCol, RJoin
using RCol, RUse
f = getglobal(RUse, Symbol(n)); call() = try string(Base.invokelatest(f, HT(1))) catch e; e isa TypeError ? "raises" : string(typeof(e)) end
print(rpad(k, 9), rpad(n, 12)); flush(stdout); r = String[]
k == "before" || (push!(r, call()); print(" ", r[end])); flush(stdout)
k == "after" && @eval using RJoin
k in ("session", "ended") && @eval @implement Q HT
push!(r, call()); print(" ", r[end]); flush(stdout)
k == "ended" && (Base.invokelatest(delete_membership, Q, HT); push!(r, call()); print(" ", r[end]))
println(r == (k == "before" ? ["1"] : k == "ended" ? ["raises", "1", "raises"] : ["raises", "1"]) ? "  right" : "  WRONG")
