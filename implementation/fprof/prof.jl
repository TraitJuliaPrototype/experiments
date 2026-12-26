# prof.jl (finding 1038): a typed solve of a scalar over many steps: where its time goes (samples by function of the solver and by leaf), and the calls that
# the code of the step leaves to dispatch, walked from `solve!` through the code it calls.   ARGS[1]: facts | plain, the policy whose code is read
using OrdinaryDiffEqTsit5, Profile
sca(u, p, t) = -0.5 * u * cos(t)
prob = ODEProblem(sca, 1.0, (0.0, 5000.0)); mk() = init(prob, Tsit5(); reltol = 1e-8, abstol = 1e-8)
solve!(mk()); go(n) = for _ in 1:n; solve!(mk()); end
go(2); print("one solve, ms: ", round(1e3 * minimum(@elapsed(go(1)) for _ in 1:20); digits = 2), "\n")
a = @allocated go(1); println("bytes per solve: ", a)
Profile.init(n = 10^7, delay = 0.0005); Profile.clear(); @profile go(300)
data, lidict = Profile.retrieve(); 
leaf = Dict{String,Int}(); incl = Dict{String,Int}(); total = 0
let stack = Base.StackTraces.StackFrame[]
    for (i, ip) in enumerate(data)
        if ip == 0
            i > 1 && data[i-1] == 0 && continue
            isempty(stack) && continue
            global total += 1; name(f) = string(f.func, " ", basename(string(f.file)), ":", f.line)
            leaf[name(stack[1])] = get(leaf, name(stack[1]), 0) + 1
            for n in unique!([string(f.func, " ", basename(string(f.file)), ":", f.line) for f in stack if !f.from_c]); incl[n] = get(incl, n, 0) + 1; end
            empty!(stack)
        else append!(stack, get(lidict, ip, Base.StackTraces.StackFrame[])); end
    end
end
top(d, n) = for (k, v) in first(sort!(collect(d); by = last, rev = true), n); println("  ", rpad(round(100v / total; digits = 1), 6), k); end
println("LEAVES, % of ", total, " samples"); top(leaf, 30); println("INCLUSIVE"); top(incl, 45)
# the calls left to dispatch
const CC = Base.Compiler
seen = Set{Any}(); sitesn = Ref(0)
function walk(sig, depth)
    (sig in seen || depth > 12) && return; push!(seen, sig)
    interp = ARGS[1] == "facts" ? CC.NativeInterpreter(Base.get_world_counter(); facts = true) : CC.NativeInterpreter(Base.get_world_counter())
    r = try; Base.code_typed_by_type(sig; interp, debuginfo = :none); catch; return; end
    for (src, rt) in r
        src isa Core.CodeInfo || continue; next = Any[]
        T(x) = x isa Core.SSAValue ? CC.widenconst(src.ssavaluetypes[x.id]) : x isa Core.Argument ? (x.n <= length(src.slottypes) ? CC.widenconst(src.slottypes[x.n]) : Any) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
        for st in src.code
            st isa Expr && st.head === :(=) && (st = st.args[2]); st isa Expr || continue
            if st.head === :invoke; ci = st.args[1]; push!(next, (ci isa Core.CodeInstance ? CC.get_ci_mi(ci) : ci).specTypes)
            elseif st.head === :call; f = T(st.args[1]); f <: Core.Builtin && f !== typeof(Core._apply_iterate) && continue; f <: Core.IntrinsicFunction && continue
                sitesn[] += 1; println("SITE  ", first(replace(string(sig), r"\s+" => " "), 90), "  ::", first(string(rt), 40), "\n        ", first(string(f, "(", join((first(string(T(x)), 70) for x in st.args[2:end]), ", "), ")"), 330)); end
        end
        for s in next; (m = Base.which(s); parentmodule(m) in (Core, Base.Compiler)) || walk(s, depth + 1); end
    end
end
walk(Tuple{typeof(solve!), typeof(mk())}, 0); println("sites ", sitesn[], " in ", length(seen), " codes read")
