# incycle.jl: the code kept for recursions through wrappers whose cycle holds each instance under one policy (finding 683): the members inline each
# other when their cycle is finished. Prints each member's kept code (statements, calls left, inlining cost), to compare trees with `diff`.
const CC = Base.Compiler
const DEFS = quote
    # a varargs wrapper, a function barrier, a pair, a keyword method, a constant passed on, a recursion through `sum`
    va(xs...) = vb(xs...); vb(x, n) = n <= 0 ? x : va(x + 1, n - 1)
    ba(x, n) = bb(x, n)::Int; bb(x, n) = n <= 0 ? x : x > 5 ? ba(x - 1, n - 1) : ba(x + 2, n - 1)
    ev(n) = n == 0 ? true : od(n - 1); od(n) = n == 0 ? false : ev(n - 1)
    ka(n; s = 1) = n <= 0 ? s : kb(n; s); kb(n; s) = ka(n - 1; s = s + 1)
    ca(n, w) = n <= 0 ? w : cb(n, 3); cb(n, w) = ca(n - 1, w) + w
    sa(v) = isempty(v) ? 0 : 1 + sum(sb, (v,)); sb(v) = sa(v[2:end])
end
module Plain end; Core.eval(Plain, DEFS)
module Facts; @static isdefined(Core, :implements) && Base.Experimental.@compiler_options facts = true; end; Core.eval(Facts, DEFS)
function kept(f, name)
    for m in methods(f), mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            src = isdefined(ci, :inferred) ? ci.inferred : nothing
            src isa String && (src = Base._uncompressed_ir(ci, src))
            if src isa Core.CodeInfo
                println(name, " ", replace(string(mi.specTypes), r"Main\.(Plain|Facts)\." => ""), " returns ", ci.rettype, ", cost ", CC.jl_ir_cost(src), ", statements ", length(src.code))
                for st in src.code; println("    ", replace(sprint(show, st), r"Main\.(Plain|Facts)\." => "", r"0x[0-9a-f]+" => "0x")); end
            else println(name, " ", replace(string(mi.specTypes), r"Main\.(Plain|Facts)\." => ""), " returns ", ci.rettype, ", no code kept"); end
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
CC.eval(:(jl_ir_cost(src) = ccall(:jl_ir_inlining_cost, UInt16, (Any,), src)))
for M in (Plain, Facts)
    println("== ", nameof(M))
    println([M.va(1, 5), M.ba(1, 5), M.ev(5), M.ka(5), M.ca(5, 1), M.sa([1, 2, 3])])
    foreach(n -> kept(getfield(M, n), n), (:va, :vb, :ba, :bb, :ev, :od, :ka, :kb, :ca, :cb, :sa, :sb))
end
