# tentative.jl <programs>: random recursion cycles of functions that all return the constant 0, some by facts in fully typed mode, some plain.
# A call into the frame's own cycle whose result is a constant may be recorded while the callee's effects are tentative (row kind 7, "constant": no target,
# nothing below). Counted: wrong rows (kind 7, but the final code of the callee has effects or a fault, so the call stays), records whose `settled_below`
# says settled while the code's own bits say it holds a fault, and `fully_typed(…)` reports that say "fully typed in a session" for such code.
using TraitWorld, Random
const CC = Base.Compiler; const SINK = Ref{Any}(0); const S = (Int, Vector{Any})
const FAULT = "SINK[] = v[1](1)"; const N = 3
c = Dict{String,Int}(); add(k) = (c[k] = get(c, k, 0) + 1); shown = Ref(0)
for seed in 1:parse(Int, ARGS[1])
    r = Xoshiro(seed); M = Module(Symbol(:T, seed)); Core.eval(M, :(import ..SINK)); same = seed % 2 == 0
    for j in 1:N; Core.eval(M, Meta.parse("function f$j end")); end
    src = String[]; mode = Bool[]
    for j in 1:N
        k = rand(r, 1:N); l = rand(r, 1:N); cl(q) = "f$q(n - 1, v)"
        ss = shuffle!(r, String[rand(r, ["n <= 0 && return 0", "n > 0 || return 0", "SINK[] = 1"]), cl(k), rand(r, [FAULT, "nothing", "nothing", cl(l)])])
        last_ = rand(r, ["0", cl(k), cl(l), "n > 1 ? $(cl(k)) : 0", "n <= 0 ? 0 : $(cl(l))"])
        push!(src, "f$j(n::Int, v::Vector{Any}) = (" * join(ss, "; ") * "; $last_)"); push!(mode, same || rand(r, Bool))
    end
    for j in 1:N; e = Meta.parse(src[j]); Core.eval(M, mode[j] ? Base.pushmeta!(e, :fully_typed_warn) : e); end
    fs = [getfield(M, Symbol(:f, j)) for j in 1:N]
    for j in randperm(r, N); precompile(fs[j], S); end
    for j in 1:N
        mode[j] || continue
        mi = Base.method_instance(fs[j], S); ci = CC.record_code_of(mi, nothing, true); ci === nothing && continue
        rec = CC.call_record(ci); rec === nothing && continue; add("records " * (same ? "same" : "cross"))
        e = CC.decode_effects(ci.ipo_purity_bits); fault = !CC.bits_settled(e); fault && add("with a fault")
        wrong = any(w -> w.kind == CC.CR_CONSTANT, rec.rows); wrong && fault && add("fault and a constant row " * (same ? "same" : "cross"))
        if fault && CC.settled_below(rec) == CC.SB_SETTLED
            add("settled_below wrong " * (same ? "same" : "cross"))
            rep = fully_typed(fs[j], S); acc = isfullytyped(rep; session = true); acc && add("REPORT ACCEPTS A SESSION " * (same ? "same" : "cross")); isfullytyped(rep) && add("CHECK ACCEPTS " * (same ? "same" : "cross"))
            (shown[] += 1) <= 6 && println("seed $seed f$j ", same ? "same" : "cross", ": closed ", isfullytyped(rep), " session ", acc, " answer ", CC.record_answer(rec), " modes $mode\n    ", join(src, "\n    "))
        end
    end
end
for k in sort!(collect(keys(c))); println(rpad(k, 44), c[k]); end
