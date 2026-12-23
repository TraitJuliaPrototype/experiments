# m424-review (E-824): calls folded into an image; the membership loaded before it, after it, declared, ended.
#      images2.jl <before|after|session|joined> <function>
using TraitWorld
k, n = ARGS; J = k == "joined"; k == "before" && @eval using SJoin
@eval using SSet, SMem, $(J ? :SUseJ : :SUse)
f = getglobal(J ? SUseJ : SUse, Symbol(n)); call() = try string(Base.invokelatest(f)) catch e; e isa TypeError ? "1" : string(typeof(e)) end
folded() = (c = Base.invokelatest(code_typed, f, ())[1][1].code; length(c) == 1 ? "(folded)" : "")
print(rpad(k, 9), rpad(n, 9)); flush(stdout); r = String[call()]; print(" ", r[end], folded()); flush(stdout)
k == "after" && @eval using SJoin
k == "session" && @eval @implement Q HT
if k in ("after", "session"); push!(r, call()); print(" ", r[end]); flush(stdout); end
Base.invokelatest(delete_membership, Q, HT); push!(r, call()); print(" ended ", r[end])
println(r == (k in ("before", "joined") ? ["2", "1"] : ["1", "2", "1"]) ? "  right" : "  WRONG")
