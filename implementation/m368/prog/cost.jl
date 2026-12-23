# m368 (E-827): what the guards cost. `cost.jl plain|traits <F> [N]`: per case F functions, each called at N (4,000) new types
# (first), the same calls again (again), in microseconds per call (medians over the functions), and the guards of the
# functions' entries. `plain` loads no trait package.
const WAY = ARGS[1]; const F = parse(Int, ARGS[2])
WAY == "traits" && @eval using TraitWorld, MD
if WAY == "traits"
    for i in 1:6; @eval (@trait $(Symbol(:Q, i))); @eval (struct $(Symbol(:M, i)) end); @eval (@implement $(Symbol(:Q, i)) $(Symbol(:M, i))); end
end
@noinline loop(h, a, vals) = (t0 = time_ns(); s = 0; for v in vals; s += Base.inferencebarrier(h)(a, v)::Int; end; (time_ns() - t0) / 1e3 / length(vals))
const NVALS = parse(Int, get(ARGS, 3, "4000")); const vals = Any[Val(i) for i in 1:NVALS]
med(v) = sort(v)[cld(length(v), 2)]
cases = WAY == "plain" ? [
    "wide, one guard" => (["F(@nospecialize(x), @nospecialize(y)) = 3", "F(x::Int, y::Int) = 1"], "\"s\""),
    "wide, three guards" => (["F(@nospecialize(x), @nospecialize(y)) = 3", "F(x::Union{Int,Float64}, y) = 1", "F(@nospecialize(x::Number), y::Int) = 2", "F(x, y::String) = 4"], "\"s\""),
    "specialized" => (["F(x, y) = 3", "F(x::Int, y::Int) = 1"], "\"s\"")] : [
    "Union{Gro,Int}, Gro, Any" => (["F(x::Union{Gro,Int}, y) = 4", "F(@nospecialize(x::Gro), y) = 2", "F(@nospecialize(x), @nospecialize(y)) = 3"], "\"s\""),
    "Gro alone, y::Int" => (["F(@nospecialize(x::Gro), @nospecialize(y)) = 3", "F(x::Gro, y::Int) = 2"], "GW(1)"),
    "two sets, the entry's method later" => (["F(x::Gro, y) = 2", "F(@nospecialize(x::Nam), @nospecialize(y)) = 3"], "NV()"),
    "two sets, the entry's method earlier" => (["F(@nospecialize(x::Nam), @nospecialize(y)) = 3", "F(x::Gro, y) = 2"], "NV()"),
    "two sets, a variable" => (["F(@nospecialize(x::Nam), @nospecialize(y)) = 3", "F(x::T, y) where {T<:Gro} = 2"], "NV()"),
    "six sets" => (["F(@nospecialize(x::Q$i), @nospecialize(y)) = $i" for i in 1:6], "M3()"),
    "plain function beside traits" => (["F(@nospecialize(x), @nospecialize(y)) = 3", "F(x::Int, y::Int) = 1"], "\"s\"")]
walk(g, x) = x isa Core.TypeMapEntry ? (while x isa Core.TypeMapEntry; g(x); x = x.next; end) :
    x isa Core.TypeMapLevel ? foreach(k -> isdefined(x, k) && walk(g, getfield(x, k)), fieldnames(Core.TypeMapLevel)) :
    x isa GenericMemory ? foreach(i -> isassigned(x, i) && walk(g, x[i]), 1:length(x)) : nothing
for (c, (name, (ms, arg))) in enumerate(cases)
    a = Float64[]; b = Float64[]; x = Core.eval(Main, Meta.parse(arg))
    fs = map(1:F) do k; f = Symbol(:c, c, :_, k); foreach(m -> Core.eval(Main, Meta.parse(replace(m, r"\bF\b" => f))), ms); Base.invokelatest(getglobal, Main, f); end
    Base.invokelatest(loop, fs[1], x, vals[1:50]); GC.gc()
    for f in fs[2:end]; push!(a, Base.invokelatest(loop, f, x, vals)); push!(b, Base.invokelatest(loop, f, x, vals)); end
    ne = 0; ng = 0; live = Any[]; T = typeof(fs[2])
    walk(e -> (e.sig isa DataType && e.sig.parameters[1] === T && (ne += 1; ng += length(e.guardsigs); length(live) < 1 && push!(live, e.guardsigs))), Core.methodtable.cache.cache)
    lc = Core.methodtable.cache.leafcache; nl = count(i -> isassigned(lc, i) && lc[i] isa Core.TypeMapEntry && lc[i].sig.parameters[1] === T, 1:length(lc))
    println("cost: ", rpad(name, 38), " first ", lpad(round(med(a); digits = 3), 8), " again ", lpad(round(med(b); digits = 3), 8), " us; wide entries ", ne, " with ", ng, " guards, exact ", nl, isempty(live) ? "" : "; the first: " * join(live[1], ", "))
end
let n = 0, g = 0, w = 0      # every entry of the process
    walk(e -> (n += 1; k = length(e.guardsigs); g += k; w += k > 0), Core.methodtable.cache.cache)
    println("cost: the process: ", n, " entries, ", w, " with guards, ", g, " guards")
end
