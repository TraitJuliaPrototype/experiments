# m424-review (E-823): finding 440 as a user meets it: the type is used, the error read, the trait implemented, the call made
# again.   field440.jl
using TraitWorld
@trait Q
struct HT; x::Int; end
struct Fi{T<:Q}; v::T; end
struct Node{T}; val::T; box::Union{Nothing,Fi{T}}; end
struct Wrap{T}; items::Vector{Fi{T}}; end
r(f) = try first(repr(Base.invokelatest(f)), 120) catch e; "RAISES " * first(replace(sprint(showerror, e), '\n' => ' '), 150) end
println("no member:  Node ", r(() -> Node{HT}(HT(1), nothing)), "\n            Wrap ", r(() -> Wrap{HT}([])))
@implement Q HT
println("a member:   Node ", r(() -> Node{HT}(HT(1), nothing)), "\n            Wrap ", r(() -> Wrap{HT}([])), "\n            fieldtypes ", fieldtypes(Node{HT}))
struct HV; x::Int; end
@implement Q HV
println("never used before: Node ", r(() -> Node{HV}(HV(1), nothing)), "\n            Wrap ", r(() -> Wrap{HV}([])))
