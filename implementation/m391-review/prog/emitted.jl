# m391-review (E-873): how many CodeInstances the JIT's root table holds after ordinary work of each kind, 500 each, and what they are; the
# memory that the process keeps.   julia -t 1,0 emitted.jl [plain: no TraitWorld]
const PLAIN = "plain" in ARGS
PLAIN || @eval using RP
PLAIN || @eval using RP: run1, nspf, nspg
const OFF = parse.(UInt, split(ENV["RV_OFF"], ","); base = 16); const BASE = UInt(cglobal(:jl_signal_pending)) - OFF[1]
tab() = OFF[5] == 0 ? nothing : (p = unsafe_load(Ptr{Ptr{Cvoid}}(BASE + OFF[5])); p == C_NULL ? nothing : unsafe_pointer_to_objref(p)::Memory{Any})
ents() = (m = tab(); m === nothing ? Any[] : Any[m[i-1] for i in 2:2:length(m) if isassigned(m, i)])
len() = (m = tab(); m === nothing ? 0 : length(m))
rss() = (GC.gc(); GC.gc(); parse(Int, split(only(filter(startswith("VmRSS"), readlines("/proc/self/status"))))[2]) ÷ 1024)
name(ci) = (mi = ci.def isa Core.MethodInstance ? ci.def : ci.def.def; mi.def isa Method ? string(mi.def.module, ".", mi.def.name) : "a block")
function top(v) d = Dict{String,Int}(); for c in v; n = name(c); d[n] = get(d, n, 0) + 1; end; first(sort!(collect(d); by = last, rev = true), 4) end
g3(::Val{k}, x) where {k} = x > 0 ? string(x, k) : "neg"
g2(v, x) = (s = 0; for i in 1:3; s += length(g3(v, x + i)); end; s)
g1(v, x) = g2(v, x) > 0 ? "ok" : "bad"
kinds = Any["functions" => k -> Base.invokelatest(g1, Val(k), 1), "blocks" => k -> Core.eval(Main, :(let s = 0; for i in 1:$k; s += i; end; s; end)),
    "reflection" => k -> Base.return_types(g1, (Val{10^6 + k}, Int)), "definitions" => k -> Core.eval(Main, :($(Symbol(:df, k))(x) = x + $k; $(Symbol(:df, k))(1))),
    "precompile" => k -> precompile(g1, (Val{2 * 10^6 + k}, Int)), "throwing blocks" => k -> try Core.eval(Main, :(let s = 0; for i in 1:$k; s += i; end; error("x"); end)) catch end]
PLAIN || append!(kinds, Any["failing member, function" => k -> run1(nspf, Val(k)), "failing member, block" => k -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($(10^6 + k))); end)),
    "failing member written in a block" => k -> try Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; nspf(Val($(2 * 10^6 + k))); end)) catch end,
    "passing member, block" => k -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspg, Val($(10^6 + k))); end))])
println("emitted: at the start ", length(ents()), " entries, table ", len(), ", ", rss(), " MB")
for (n, f) in kinds
    a = ents(); r0 = rss(); for k in 1:500; f(k); end; b = ents(); new = Base.IdSet{Any}(b); foreach(x -> delete!(new, x), a)
    println("emitted: 500 ", n, ": +", length(b) - length(a), " entries ", top(new), ", table ", len(), ", ", rss() - r0, " MB more")
end
