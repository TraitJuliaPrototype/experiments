# w198-review: the declared functions kept per world (`_declared_functions`, keyed by the world counter and the length
# of the session's list of `@declare`d functions). (a) a function declared by `@declare` at the same world as a kept
# list: found; (b) a package loaded after a kept list (a new world): its declared functions found; (c) the list a
# member's check reads after each. Lines `declcache: …`.
using TraitWorld
const TW = TraitWorld
say(xs...) = println("declcache: ", xs...)
has(f) = any(g -> g === f, TW._declared_functions())
l0 = TW._declared_functions(); w0 = Base.get_world_counter()
say("kept list: ", length(l0), " functions at world ", w0)
module DC
using TraitWorld
@trait Q begin
    qv(x::Q)::Int
end
dcf(x::Int) = x
end
w1 = Base.get_world_counter(); l1 = TW._declared_functions()
say("after a module with a method (world ", w0, " -> ", w1, "): ", length(l1), " functions")
r = try @eval(DC, @declare dcf(x::Int)::Int); "declared" catch e; "raised " * first(sprint(showerror, e), 160) end
w2 = Base.get_world_counter()
say("@declare dcf: ", r, "; world ", w1, " -> ", w2, "; dcf in the list: ", has(DC.dcf))
# a declaration written without the library's path and without a new world: what the kept list shows
module DC2
dcg(x::Int) = x
end
TW._declared_functions(); w3 = Base.get_world_counter()
e = Core.svec(Tuple{typeof(DC2.dcg), Int}, Int, nothing, DC2, :none, 0)
ccall(:jl_declare_signature, Cvoid, (Any, Any), DC2.dcg, e)
w4 = Base.get_world_counter()
say("jl_declare_signature called directly: world ", w3, " -> ", w4, "; dcg has entries: ", !isempty(TW._entries(DC2.dcg)), "; dcg in the kept list: ", has(DC2.dcg))
TW._DECLARED_FNS[] = nothing
say("after a reset: dcg in the list: ", has(DC2.dcg))
t = time(); for _ in 1:100; TW._declared_set_problems(Base.Equatable, Rational{Int}); end
say("_declared_set_problems(Equatable, Rational{Int}) x100: ", round((time() - t) * 10, digits = 3), " ms each")
