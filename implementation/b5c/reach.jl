# E-929: the entries of the two cores that the demonstrators' programs reach, by verdict. The programs build with 0 errors
#        (the present build, run in a session as b5 runs it), so a reached entry builds at the program's types.
# E-930: the entries that do not pass, each checked as a build of its own at example types (b5's protocol for passed entries:
#        a stand-in at Float64, a column at Vector{Float64}; a box or an open type is not asked).
include(joinpath(@__DIR__, "..", "b5", "onepass.jl"))
ENV["ODE_PLAIN"] = "0"; ENV["ODE_AD"] = "0"; ENV["TABLE_PLAIN"] = "0"
app(name) = read(joinpath(ENV["B5R"], "experiments/implementation/w135/apps/$name.jl"), String)
module AppO; using TraitWorld; end
module AppT; using TraitWorld; end
include_string(AppO, replace(app("ode"), "include(\"verify.jl\")" => "nothing", "include(\"jllhole.jl\")" => "", "(@main)" => "tmain"))
include_string(AppT, replace(app("table"), "include(\"verify.jl\")" => "nothing", "(@main)" => "tmain"))
import TraitTables, TraitDifferentialEquations
const ODECore = TraitDifferentialEquations.ODECore
function entry_instance(v)
    sub(T, d = 0) = d > 12 ? T : T isa DataType && T.name === (TW.Opaque.body::DataType).name ? Float64 :
        T isa DataType && T.name.name === :Dynamic && occursin("Column", string(T)) ? Vector{Float64} :
        T isa DataType && !isempty(T.parameters) ? T.name.wrapper{Any[sub(p, d + 1) for p in T.parameters]...} : T
    sub(v.sig)
end
function check1(sig, world)
    ms = Base._methods_by_ftype(sig, 1, world); (ms isa Vector && length(ms) == 1) || return nothing
    mi = CC.specialize_method(ms[1])
    es, _ = TW._with_build_settings(() -> CC.closed_check(Any[mi], world, BASE))
    [e.second for e in es if !e.first && !(e.second isa CC.TrimVerifier.DeclaredWider) && !(e.second isa CC.TrimVerifier.NoMethod)]
end
function reached(tmain)
    world = Base.get_world_counter()
    ms = Base._methods_by_ftype(Tuple{typeof(tmain),Vector{String}}, 1, world); mi = CC.specialize_method(ms[1])
    p = present(Any[mi], world)
    S = Base.IdSet{Any}(); for c in p.owner.codes; m = CC.get_ci_mi(c).def; m isa Method && push!(S, m); end
    G = Base.IdSet{Any}(); for m in mis_of(p.infos); m.def isa Method && push!(G, m.def); end
    (; inferred = S, generated = G, errors = p.errors, rounds = p.rounds)
end
inmod(m, M) = (x = m; while true; x === M && return true; y = parentmodule(x); y === x && return false; x = y; end)
for (label, M, prog) in (("TableCore", TraitTables.TableCore, AppT.tmain), ("ODECore", ODECore, AppO.tmain))
    r = check_bounds(M); world = Base.get_world_counter()
    R = reached(prog)
    println("### ", label, ": entries ", length(r.verdicts), ", pass ", count(v -> v.verdict === :pass, r.verdicts), "; the program: rounds ", R.rounds, ", errors ", R.errors)
    entries = Base.IdSet{Any}(); for v in r.verdicts; push!(entries, v.method); end
    println("methods of the module the program infers: ", count(m -> inmod(m.module, M), collect(R.inferred)), ", of them entries of the check ", count(m -> m in entries, collect(R.inferred)),
        "; generated: ", count(m -> inmod(m.module, M), collect(R.generated)), ", entries ", count(m -> m in entries, collect(R.generated)))
    tab = Dict{Any,Int}(); seen = Base.IdSet{Any}()
    for v in r.verdicts
        v.method in seen && continue; push!(seen, v.method)
        k = (v.verdict, v.method in R.generated ? :generated : v.method in R.inferred ? :inlined : :not_reached); tab[k] = get(tab, k, 0) + 1
        v.verdict === :pass || k[2] === :not_reached || println("REACHED\t", label, "\t", v.verdict, "\t", k[2], "\t", v.method.name, "\t", basename(string(v.method.file)), ":", v.method.line)
    end
    println("E-929 (verdict, reached) => distinct entry methods: ", sort!(collect(tab); by = string))
    k = Dict{Any,Int}()
    for v in r.verdicts
        v.verdict === :pass && continue
        sig = try entry_instance(v) catch; nothing end
        key = if sig === nothing || !(sig isa Type) || !Base.isdispatchtuple(sig) || occursin("Dynamic{", string(sig)); :not_asked
        else es = try check1(sig, world) catch err; Any[err] end; es === nothing ? :not_asked : isempty(es) ? :builds : :errors end
        k[(v.verdict, key)] = get(k, (v.verdict, key), 0) + 1
        key === :not_asked || println("INST\t", label, "\t", v.verdict, "\t", key, "\t", sh(sig, 150))
    end
    println("E-930 (verdict, built at example types) => entries: ", sort!(collect(k); by = string))
end
