# W-194 (E-622, the pattern): a closed build's rounds (compiler §7.6) at a member whose own code adds a member one level
# deeper. `main` stores `GW(n)` at a place typed by the trait `Grow`; the member's operation stores `GW(w)`, a member one
# level deeper, at such a place too, in a branch the run never takes. Each round reads the code for the types it puts
# at the trait's places, and a round adds a member: the rounds' bound (16, then the set is saturated) ends it. The
# build's check of `main` in this session (`Compiler.closed_check`), its time, its codes and the members of `Grow` it
# counted.
#     julia --project=<TraitWorld> p_rounds.jl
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
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
t = time()
try
    CC.closed_check(Any[mi], world, nothing; keep)
    members = CC.closed_candidates(Grow)
    println("closed_check(main): ", round(time() - t, digits = 2), " s, ", length(keep.codes), " codes, members of Grow ",
            members === nothing ? "?" : length(members), ", deepest ",
            members === nothing || isempty(members) ? "-" : maximum(T -> count("GW{", string(T)), members))
finally
    CC.closed_drop!(keep, world)
end
println("p_rounds: done, rss ", Sys.maxrss() ÷ 2^20, " MB")
