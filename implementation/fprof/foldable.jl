# foldable.jl (E-1002): what the compiler can evaluate at compile time, by the plain policy and by facts: the effects recorded with every piece of code of Base
# that the system image holds.   ARGS[1]: facts | plain; ARGS[2]: the file written (signature, effects, one per line)
const CC = Base.Compiler; const byfacts = ARGS[1] == "facts"; n = 0
fold(e) = CC.is_foldable(e, true)
q1() = VERSION >= v"1.12"; q2() = hasfield(Pair{Int,Int}, :first); q3() = promote_type(Int, Float64); q4() = eltype(Tuple{Int,Float64}); q5() = Base.promote_typejoin(Int, Nothing)
const I = byfacts ? CC.NativeInterpreter(Base.get_world_counter(); facts = true) : CC.NativeInterpreter(Base.get_world_counter())
open(ARGS[2], "w") do io
    Base.visit(Core.methodtable) do m
        m isa Method || return true; Base.moduleroot(parentmodule(m)) in (Base, Core) && !(parentmodule(m) === CC || startswith(string(parentmodule(m)), "Base.Compiler")) || return true
        for mi in Base.specializations(m)
            mi === nothing && continue; isdefined(mi, :cache) || continue; c = mi.cache
            while true
                pol = !isdefined(CC, :ci_policy_facts) || CC.ci_policy_facts(c) == byfacts
                if c.owner === nothing && pol && c.max_world == typemax(UInt); println(io, fold(CC.decode_effects(c.ipo_purity_bits)) ? 1 : 0, "\t", m.name, " ", basename(string(m.file)), ":", m.name === :kwcall ? 0 : m.line, "\t", replace(string(mi.specTypes), '\n' => ' ', '\t' => ' ')); global n += 1; break; end
                isdefined(c, :next) || break; c = c.next
            end
        end; true
    end
end
println(ARGS[1], ": ", n, " codes of Base")
# the solver's question, piece by piece
for q in (q1, q2, q3, q4, q5); r = Base.code_typed(q; interp = I); println(q, ": ", isempty(r) ? "?" : last(r[1].first.code)); end
for (f, t) in ((>=, (VersionNumber, VersionNumber)), (isless, (VersionNumber, VersionNumber)), (Base.typejoin, (Any, Any))); println(f, " ", t, ": ", Base.infer_effects(f, t; interp = I)); end
if byfacts
    want = Set(eachline(ARGS[3])); roots = Dict{String,Vector{String}}(); seen = 0; none = String[]
    T(src, x) = x isa Core.SSAValue ? CC.widenconst(src.ssavaluetypes[x.id]) : x isa Core.Argument ? (x.n <= length(src.slottypes) ? CC.widenconst(src.slottypes[x.n]) : Any) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
    Base.visit(Core.methodtable) do m
        m isa Method || return true; Base.moduleroot(parentmodule(m)) in (Base, Core) || return true
        for mi in Base.specializations(m)
            mi === nothing && continue; k = replace(string(mi.specTypes), '\n' => ' ', '\t' => ' '); k in want || continue; global seen += 1; own = false
            r = try; Base.code_typed_by_type(mi.specTypes; interp = I, debuginfo = :none); catch; continue; end
            for (src, _) in r; src isa Core.CodeInfo || continue
                for st in src.code; st isa Expr && st.head === :(=) && (st = st.args[2]); st isa Expr && st.head === :call || continue; f = T(src, st.args[1])
                    (f <: Core.Builtin || f <: Core.IntrinsicFunction) && continue
                    own = true; push!(get!(Vector{String}, roots, first(string(f, "(", join((first(string(T(src, x)), 40) for x in st.args[2:end]), ", "), ")"), 170)), string(m.name, " ", basename(string(m.file)), ":", m.line)); end; end
            own || push!(none, string(m.name, " ", basename(string(m.file)), ":", m.line))
        end; true
    end
    println("read again: ", seen, "; without a dispatched call of their own (lost through a callee, or for another reason): ", length(none))
    println("THE DISPATCHED CALLS, by how many codes hold one"); for (k, v) in first(sort!(collect(roots); by = x -> -length(unique(x[2]))), 70); u = unique(v); println(lpad(length(u), 5), "  ", rpad(k, 90), "  in ", join(first(u, 4), ", ")); end
end
