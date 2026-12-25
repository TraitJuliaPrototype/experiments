# why.jl <package,...>: the validation done, its own log read: the deep instances it ended (their bit "rests on facts" is set), by the cause it gives, and the first cause
# below a chain. A cause that is not another instance is a root.
const C = Base.Compiler; const RU = C.ReinferUtils; const LOG = RU.debug_method_invalidation(true)
for p in split(ARGS[1], ","); Core.eval(Main, Meta.parse("using $p")); end
one(s, n = 170) = first(replace(string(s), r"\s+" => " "), n)
const W = IdDict{Any,Any}()
let i = 1; while i <= length(LOG)
    if LOG[i] isa Core.CodeInstance && i + 2 <= length(LOG) && LOG[i+1] == "verify_methods"; get!(() -> Any[], W, LOG[i]); push!(W[LOG[i]], LOG[i+2]); i += 3; else i += 1; end; end; end
deep(c) = (c.flags & 0x10) != 0; n(c) = one(C.get_ci_mi(c).specTypes)
roots = [c for (c, w) in W if deep(c) && !any(x -> x isa Core.CodeInstance && x !== c && haskey(W, x) && deep(x), w)]
println("SUM ended by the validation ", length(W), ", deep of them ", count(deep, keys(W)), ", deep with no deep cause below ", length(roots))
for c in roots
    println("ROOT ", c.max_world == typemax(UInt) ? "holds" : "ended", " policy ", (c.flags & 0x20) != 0 ? "facts" : "plain", " ", n(c))
    for w in W[c]; println("     cause ", w isa Core.CodeInstance ? "instance " * n(w) * (deep(w) ? " deep" : " NOT DEEP") : one(w)); end
    ln = LOG; for i in 1:length(ln)-1; ln[i] === c && i > 3 && ln[i-1] isa Vector && println("     asked ", one(ln[i-1], 300)); end
end
