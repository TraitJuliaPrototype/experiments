# roots.jl <package,...>: with the validation of deep code skipped: every deep instance that holds and records a dispatch that finds other methods now (it is stale), by the
# method that changed it (an extension shows as PIRATE: it is its package's): whose method it is, and whether its package owns a name of the signature (else it is a pirate's). `below`: what rests on such an instance.
for p in split(ARGS[1], ","); Core.eval(Main, Meta.parse("using $p")); end
const C = Base.Compiler; const RU = C.ReinferUtils
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
rootof(m::Module) = Base.moduleroot(m)
function owns(@nospecialize(x), r::Module)
    x isa TypeVar && return owns(x.ub, r); x isa UnionAll && return owns(x.body, r) || owns(x.var, r); x isa Union && return owns(x.a, r) || owns(x.b, r)
    x isa Core.TypeofVararg && return isdefined(x, :T) && owns(x.T, r)
    x isa DataType && return rootof(parentmodule(x)) === r || any(p -> owns(p, r), x.parameters)
    false
end
pirate(m::Method) = !owns(m.sig, rootof(m.module))
const W = Base.get_world_counter(); const direct = IdDict{Any,Vector{Any}}(); const stale = Base.IdSet{Any}(); const all = Any[]
const MANY = Any[]          # calls that more than 30 methods meet now: not judged
now(@nospecialize sig) = (x = Base._methods_by_ftype(sig, 30, W); x === nothing ? (push!(MANY, sig); nothing) : Any[y.method for y in x])
const memo = IdDict{Any,Any}(); look(@nospecialize sig) = haskey(memo, sig) ? memo[sig] : (memo[sig] = now(sig))      # by identity: Julia's hash of many types is one value
function check(c, @nospecialize(sig), old, call)
    ms = look(sig); ms === nothing && return
    for m in ms; m in old || (push!(get!(() -> Any[], direct, m), (c, sig)); push!(stale, c)); end
end
Base.visit(Core.methodtable) do m
    m isa Method || return
    for mi in Base.specializations(m)
        isdefined(mi, :cache) || continue; c = mi.cache
        while true
            c.owner === nothing && c.max_world == typemax(UInt) && (c.flags & 0x10) != 0 && push!(all, c)
            isdefined(c, :next) || break; c = c.next
        end
    end
end
t0 = time()
function scan(); for c in all
    es = c.edges; i = 1
    while i <= length(es)
        e = es[i]
        if e isa Int
            sig = es[i+1]; n = abs(e)
            C.is_absence_sig(sig) || check(c, sig, Any[RU.get_method_from_edge(es[i+1+j]) for j in 1:n], true)
            i += 2 + n
        elseif e isa Union{Core.CodeInstance,Core.MethodInstance}
            mi = e isa Core.CodeInstance ? C.get_ci_mi(e) : e
            mi.def isa Method && !C.is_absence_sig(mi.def.sig) && check(c, mi.specTypes, Any[mi.def], false)
            i += 1
        elseif e isa Type && i < length(es); i += 2      # an invoke, or a call without a list
        else i += 1; end
    end
end; end
scan(); println(stderr, "scanned in ", round(time() - t0), " s, ", length(memo), " calls; more than 30 methods meet ", length(MANY))
nd = length(stale)
function grow!(); grew = true; while grew
    grew = false
    for c in all; c in stale && continue; any(e -> e isa Core.CodeInstance && e in stale, c.edges) && (push!(stale, c); grew = true); end
end; end
grow!()
println("SUM deep instances ", length(all), ", stale by a call of their own ", nd, ", with what rests on them ", length(stale))
for (m, v) in sort!(collect(direct); by = x -> -length(x[2]))
    c, sig = v[1]
    println("ROOT ", length(v), pirate(m) ? "  PIRATE  " : "  owned   ", m.module, "  ", one(m.sig, 150), "\n        call ", one(sig, 150), C.is_fact_sig(sig) ? "  [fact]" : "  [NO FACT]", "\n        in ", one(C.get_ci_mi(c).specTypes, 150))
end
