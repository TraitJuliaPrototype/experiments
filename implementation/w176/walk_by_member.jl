# W-176 (open issue 255's first step): the memberships the load of the last package named activates (after loading
# the others), each classed by its member's type, and weighted by the methods its walk replays:
#   own       the member's type names a type of the declaring package, outside a variable's bound (proposal (a): no code outside that
#             package's image can be at it, and the image's own code was compiled with the membership in force)
#   new-other the member's types are new with the load but none is the declaring package's (another image's)
#   before    the member's types were all in the session before the load
# Run with JULIA_MEMBERSHIP_LOG=1 and stderr to a file; then walk_by_member.py <stdout> <stderr> joins the replays.
#     JULIA_MEMBERSHIP_LOG=1 julia --project=<env> walk_by_member.jl Pkg1 ... PkgN > out 2> log
for p in ARGS[1:end-1]; Core.eval(Main, :(using $(Symbol(p)))); end
before = Set{Module}(Base.moduleroot(m) for m in values(Base.loaded_modules))
n0 = Int(ccall(:jl_activated_memberships_count, Csize_t, ()))
Core.println(Core.stderr, "=== START")
Core.eval(Main, :(using $(Symbol(ARGS[end]))))
Core.println(Core.stderr, "=== END")
list = ccall(:jl_activated_memberships, Any, ())::Core.SimpleVector
function roots!(acc, @nospecialize(t), seen = IdSet{Any}())
    t in seen && return acc; push!(seen, t)
    # a variable's bound is not counted: `Compiled{Z} where Z<:X` covers foreign members of X
    if t isa UnionAll; roots!(acc, t.body, seen)
    elseif t isa Union; roots!(acc, t.a, seen); roots!(acc, t.b, seen)
    elseif t isa TypeVar
    elseif t isa DataType
        push!(acc, Base.moduleroot(t.name.module))
        for p in t.parameters; roots!(acc, p, seen); end
    end
    return acc
end
for i in n0+1:length(list)
    e = list[i]
    getfield(e, :max_world) == typemax(UInt) || continue
    S = getfield(e, :member); d = Base.moduleroot(getfield(e, :declarer))
    rs = roots!(Set{Module}(), S)
    cls = d in rs ? "own" : any(r -> !(r in before), rs) ? "new-other" : "before"
    println("M\t", cls, "\t", getfield(e, :declarer), "\t", S, "\t", getfield(e, :instance))
end
