# m305 (W-196, E-627): `../w194/pattern/p_rounds.jl` (a closed build's check of `main`, whose member's operation stores a
# member one level deeper at a place typed by the trait, in a branch never taken) with the library's hook wrapped to
# print each member it is asked for (as `../w194/pattern/p_member.jl` does), so that a run that does not end shows where
# its time goes: the member queue, if the members checked grow one level at a time.
#     julia -t 2 --project=<TraitWorld> p_rounds_trace.jl
using TraitWorld
const CC = Base.Compiler
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
struct Place; g::Grow; end
const DEEPER = Ref(false)
gsz(w::GW) = DEEPER[] ? gsz(Place(GW(w)).g) : 1
@implement Grow GW{P} where {P}
function main(args::Vector{String})::Cint
    p = Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
const NCHECK = Ref(0)
const DEEPEST = Ref(0)
function tracing_hook(@nospecialize(T), @nospecialize(X))
    NCHECK[] += 1
    d = count("GW{", string(T))
    d > DEEPEST[] && (DEEPEST[] = d)
    (NCHECK[] <= 40 || NCHECK[] % 100 == 0) && Core.println(Core.stdout, "  check ", NCHECK[], ": GW^", d, " ", X)
    return TraitWorld._member_hook(T, X)
end
precompile(tracing_hook, (Any, Any))
ccall(:jl_set_member_hook, Cvoid, (Any,), tracing_hook)
function watch()
    for t in 5:5:3600
        sleep(5)
        Core.println(Core.stdout, "  after ", t, " s: ", NCHECK[], " checks, the deepest GW^", DEEPEST[])
    end
end
precompile(watch, ())
Threads.nthreads() > 1 && Threads.@spawn watch()
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
t = time()
try
    CC.closed_check(Any[mi], world, nothing; keep)
    members = CC.closed_candidates(Grow)
    println("closed_check(main): ", round(time() - t, digits = 2), " s, ", length(keep.codes), " codes, members of Grow ",
            members === nothing ? "?" : length(members), ", deepest ",
            members === nothing || isempty(members) ? "-" : maximum(T -> count("GW{", string(T)), members),
            "; the hook asked ", NCHECK[], " times, the deepest GW^", DEEPEST[])
finally
    CC.closed_drop!(keep, world)
end
println("p_rounds: done, rss ", Sys.maxrss() ÷ 2^20, " MB")
