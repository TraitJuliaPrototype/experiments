# Point 3, a third kind: a type computed from values (`eltype(vs)`), which the call does not say. SortedMaps as it is, and with
# mapvalues and groupby stating the function's result as a variable.
using TraitWorld
const B = TraitWorld.Bounds
const SRC = read(joinpath(@__DIR__, "../../comp/typed/SortedMaps/src/SortedMaps.jl"), String)
const NEW = replace(SRC,
"""function mapvalues(f::F, m::SortedMap) where {F}
    vs = map(f, m.vs)
    out = SortedMap{eltype(m.ks),eltype(vs)}()
    append!(out.ks, m.ks)
    append!(out.vs, vs)
""" => """function mapvalues(f::Callable{Tuple{V},W}, m::SortedMap{K,V}) where {K,V,W}
    out = SortedMap{K,W}()
    append!(out.ks, m.ks)
    for v in m.vs; push!(out.vs, f(v)); end
""",
"""function groupby(f::F, items) where {F}
    ks = map(f, items)
    out = SortedMap{eltype(ks),Vector{eltype(items)}}()
    for (k, x) in zip(ks, items)
        push!(get!(() -> eltype(items)[], out, k), x)
""" => """function groupby(f::Callable{Tuple{X},K}, items::Iterable{X}) where {K,X}
    out = SortedMap{K,Vector{X}}()
    for x in items
        push!(get!(() -> X[], out, f(x)), x)
""")
@assert length(NEW) != length(SRC) && !occursin("eltype(vs)", NEW) && !occursin("eltype(ks)", NEW)
const TYP = replace(NEW, "mapvalues(f::Callable{Tuple{V},W}, m::" => "mapvalues(f::Callable{Tuple{V},W}, ::Type{W}, m::", "groupby(f::Callable{Tuple{X},K}, items::" => "groupby(f::Callable{Tuple{X},K}, ::Type{K}, items::")
for (name, src) in (:before => SRC, :after => NEW, :typed => TYP)
    println("=== ", name)
    Base.include_string(Main, replace(src, "module SortedMaps" => "module SM_$name"), "SortedMaps_$name.jl")
    M = Base.invokelatest(getglobal, Main, Symbol(:SM_, name))
    for v in Base.invokelatest(B.check_bounds, M).verdicts
        (v.verdict === :pass && !(v.method.name in (:mapvalues, :groupby))) && continue
        println("   ", v.method.name, " @", v.method.line, "  ", v.verdict, "  rt=", v.rt)
        for f in v.faults; println("        fault ", f.kind, ": ", first(string(f.what), 260)); end
    end
    show_(l, f) = println("   ", rpad(l, 60), try repr(Base.invokelatest(f)) catch e; "RAISES " * first(replace(sprint(showerror, e), "\n" => " | "), 200) end)
    m = Base.invokelatest(() -> M.SortedMap(["a" => 1, "b" => 2]))
    if name === :typed
        show_("mapvalues(v -> 2v, Int, m)", () -> M.mapvalues(v -> 2v, Int, m))
        show_("mapvalues(v -> v > 1 ? missing : 0.5, Union{Missing,Float64}, m)", () -> M.mapvalues(v -> v > 1 ? missing : 0.5, Union{Missing,Float64}, m))
        show_("groupby(iseven, Bool, [1, 2, 3])", () -> M.groupby(iseven, Bool, [1, 2, 3]))
        continue
    end
    show_("mapvalues(v -> 2v, m)", () -> M.mapvalues(v -> 2v, m))
    show_("mapvalues(v -> v > 1 ? missing : 0.5, m)", () -> M.mapvalues(v -> v > 1 ? missing : 0.5, m))
    show_("   its type", () -> typeof(M.mapvalues(v -> v > 1 ? missing : 0.5, m)))
    show_("groupby(iseven, [1, 2, 3])", () -> M.groupby(iseven, [1, 2, 3]))
    show_("   its type", () -> typeof(M.groupby(iseven, [1, 2, 3])))
end
