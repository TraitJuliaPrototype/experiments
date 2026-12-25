# local.jl: finding 951 in a session's check. Two callers of one call at a constant; the program is edited so that only the second is left and a member is added
using TraitWorld
const TW = TraitWorld
get(ENV, "PATCH", "") == "1" && include(joinpath(@__DIR__, "fix951.jl"))
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
loud(d::Dog) = 1
loud(d::Pet) = (Base.inferencebarrier(1) + 1)::Int
Base.@constprop :aggressive look(a::Vector{Animal}, k::Int) = k == 1 ? loud(a[1]) : k == 2 ? length(string(k)) : 0
@noinline one(v::Vector{Animal}) = look(v, 1)
@noinline two(v::Vector{Animal}) = look(v, 1)
says(r) = (isfullytyped(r) ? "yes" : "no", length(r.refusals))
function main(args::Vector{String})
    v = Animal[Dog(1)]; println(Core.stdout, one(v)::Int); println(Core.stdout, two(v)::Int); return 0
end
function shows(what)
    println("-- ", what)
    k = TW._LAST_ANSWER[]; t = k.tables
    println("members_read: ", [x for x in keys(t.members_read) if x.def.module === Main])
    println("reads: ", [string(x) for x in k.reads if (x isa Core.MethodInstance ? x : x.linfo).def.module === Main])
    for f in (one, two, look, main), m in methods(f), mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            if ci.owner !== nothing
                println(mi.specTypes, " holds ", ci.max_world == typemax(UInt), " src ", typeof(ci.inferred))
                for e in ci.edges; e isa Core.CodeInstance && println("      ", e.def, " cached ", ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(e), e) != 0, " holds ", e.max_world == typemax(UInt)); end
            end
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
const CC = Core.Compiler
# (FRESH=1: only the edited program is asked about, the first question of its process)
get(ENV, "FRESH", "") == "1" || println("first: ", says(fully_typed(main, (Vector{String},))))
get(ENV, "SHOW", "") == "1" && Base.invokelatest(shows, "first")
function main(args::Vector{String})
    v = Animal[Dog(1)]; push!(v, Pet("a")); println(Core.stdout, two(v)::Int); return 0
end
println(get(ENV, "FRESH", "") == "1" ? "edited, in a fresh process: " : "edited, kept: ", says(fully_typed(main, (Vector{String},))))
get(ENV, "SHOW", "") == "1" && Base.invokelatest(shows, "edited")
TW._drop_kept_checks!(); isdefined(TW, :_KEEP_CHECKS) && (TW._KEEP_CHECKS[] = false)
println("edited, from nothing: ", says(fully_typed(main, (Vector{String},))))
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
