# w198-review: what `_declared_set_problems` checks at `Equatable`. `==(a::A, b::B)::Bool where {A <: Equatable,
# B <: Equatable}` is checked at the member in both places at once (`==(::M, ::M)`); a member whose `==` against another
# member (`Int`) is not a `Bool`: accepted? And what a method at `Equatable` returns then. Lines `eqmixed: …`.
using TraitWorld
say(xs...) = println("eqmixed: ", xs...)
struct M2; x::Int; end
Base.:(==)(a::M2, b::M2) = a.x == b.x
Base.:(==)(a::M2, b::Int) = a.x == b ? true : missing
Base.:(==)(a::Int, b::M2) = b == a
r = try @eval(@implement Base.Equatable M2); "accepted" catch e; "refused: " * first(replace(sprint(showerror, e), '\n' => ' '), 200) end
say("@implement Base.Equatable M2 (== at (M2, M2) a Bool, at (M2, Int) maybe missing): ", r)
g(x::Base.Equatable, y::Base.Equatable) = x == y
v = try repr(g(M2(1), 2)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 200) end
say("g(M2(1), 2), a method at Equatable: ", v, "; inferred ", Base.infer_return_type(g, (M2, Int)))
