# chk1: b5s1's verdict on the first round's ports: does each entry that passes also build whole, at example types under its bounds?
#     SETTING=on one.sh ahead_ports.jl <label> <sources, e.g. first/containers> <modules…>      (../b5s1/cores_ahead.jl's protocol; its two cores: ahead.sh)
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
Base.with_logger(() -> (include("../arch2/tier.jl"); include(joinpath(@__DIR__, ARGS[1], "trait.jl"))), Base.CoreLogging.NullLogger())
stand(T) = T isa DataType && (T.name === (TW.Opaque.body::DataType).name || startswith(string(T.name.name), "Opaque_"))
# (the first of these types that lies in the entry's own signature)
function at(sig, X, d = 0)
    stand(sig) && return X
    sig isa DataType && !isempty(sig.parameters) && d < 12 ? (try sig.name.wrapper{Any[at(p, X, d + 1) for p in sig.parameters]...} catch; sig end) : sig
end
const wrong = Ref(0)
for M in getglobal.(Ref(Main), Symbol.(ARGS[2:end]))
    r = Base.invokelatest(builds_ahead, M); world = Base.get_world_counter(); base = TW._build_base(); tab = Dict{Any,Int}()
    show(IOContext(stdout, :limit => false), MIME"text/plain"(), r); println()
    for e in r.entries
        e.verdict.verdict === :pass || continue
        ks = Symbol[]
        for X in (Float64, Int, String, Vector{Float64}, UnitRange{Int}, Vector{Int}, Dict{String,Any})
            s = at(e.verdict.sig, X)
            s isa DataType && Base.isdispatchtuple(s) && !occursin(r"Dynamic\{|Opaque", string(s)) || continue
            ms = Base._methods_by_ftype(s, -1, world)
            ms isa Vector && length(ms) == 1 && ms[1].method === e.verdict.method || continue
            k = B.ask_build(s, world, base).state; push!(ks, k)
            k === :fails && println("  fails: ", s, "  (the entry: ", e.state, ")")
        end
        k = isempty(ks) ? :not_asked : :fails in ks ? :fails : all(==(:builds), ks) ? :builds : :other
        tab[(e.state, k)] = get(tab, (e.state, k), 0) + 1
        wrong[] += e.state === :builds && k === :fails
    end
    println(M, ": ", length(r.entries), " entries; (state, the entry built whole at example types) => passed entries: ", sort!(collect(tab); by = string))
end
println("entries that `builds` and do not: ", wrong[])
