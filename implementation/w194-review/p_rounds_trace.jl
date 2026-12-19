# W-194 review (E-625): where `../w194/pattern/p_rounds.jl` spends its time. The same program (a member `GW{P}` of
# `Grow` whose operation stores a member one level deeper at a place typed by `Grow`, in a branch never taken), with:
# - a line before each step (the definitions, the membership, the build's check), so a hang before the check shows;
# - the library's member hook wrapped (as `../w194/pattern/p_member.jl` does) to count the members it is asked for
#   and their nesting, each with whether the build's check is in progress;
# - a second thread that prints every 5 s the hook's count, the deepest member asked, and the members of `Grow` the
#   closed build's tables hold (`closed_candidates`), so the member queue and the build's rounds can be told apart.
#     julia -t 2 --project=<TraitWorld> p_rounds_trace.jl
using TraitWorld
const CC = Base.Compiler
say(s) = (Core.println(Core.stdout, s); nothing)
say("step: definitions")
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
struct Place; g::Grow; end
const DEEPER = Ref(false)
gsz(w::GW) = DEEPER[] ? gsz(Place(GW(w)).g) : 1
const NCHECK = Ref(0)
const DEEPEST = Ref(0)
const INCHECK = Ref(false)
const NIN = Ref(0)
nest(@nospecialize T) = count("GW{", string(T))
function tracing_hook(@nospecialize(T), @nospecialize(X))
    NCHECK[] += 1
    INCHECK[] && (NIN[] += 1)
    d = nest(T); d > DEEPEST[] && (DEEPEST[] = d)
    (NCHECK[] <= 12 || NCHECK[] % 200 == 0) && Core.println(Core.stdout, "  hook ", NCHECK[], ": GW^", d, " at ", X,
                                                            INCHECK[] ? " (in the build's check)" : "")
    return TraitWorld._member_hook(T, X)
end
precompile(tracing_hook, (Any, Any)); precompile(nest, (Any,))
ccall(:jl_set_member_hook, Cvoid, (Any,), tracing_hook)
say("step: membership")
@implement Grow GW{P} where {P}
function main(args::Vector{String})::Cint
    p = Place(GW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
cands() = (c = CC.closed_candidates(Grow); c === nothing ? (-1, 0) : (length(c), isempty(c) ? 0 : maximum(nest, c)))
function watch()
    for t in 5:5:3600
        sleep(5)
        c = try cands() catch; (-2, 0) end
        Core.println(Core.stdout, "  after ", t, " s: hook asked ", NCHECK[], " (", NIN[], " in the check), deepest GW^",
                     DEEPEST[], "; closed_candidates(Grow) ", c[1], ", deepest GW^", c[2], "; rss ", Sys.maxrss() ÷ 2^20, " MB")
    end
end
precompile(watch, ()); precompile(cands, ())
Threads.nthreads() > 1 && Threads.@spawn watch()
say("step: the build's check")
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
t = time()
INCHECK[] = true
try
    CC.closed_check(Any[mi], world, nothing; keep)
    INCHECK[] = false
    c = cands()
    say("closed_check(main): $(round(time() - t, digits = 2)) s, $(length(keep.codes)) codes, members of Grow $(c[1]), deepest GW^$(c[2]); hook asked $(NCHECK[])")
finally
    CC.closed_drop!(keep, world)
end
say("p_rounds_trace: done")
