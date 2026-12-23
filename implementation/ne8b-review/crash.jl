# ne8b-review (E-767): a constructor of a type with a trait bound, called before the argument's type joins the trait, and again
# after it: Julia folded the application to a raise, with no edge to the membership.      SETTING=off
using TraitWorld
struct HT; x::Int; end
struct Foo{T<:Base.Equatable}; v::T; end
make(x::HT) = Foo{HT}(x)
println("before: ", try make(HT(1)) catch e; first(sprint(showerror, e), 120) end)
eval(Meta.parseall("Base.:(==)(a::HT, b::HT)::Bool = a.x == b.x; Base.hash(a::HT, h::UInt)::UInt = hash(a.x, h); @implement Base.Equatable HT"))
println("in new code: ", Base.invokelatest(eval, :(Foo{HT}(HT(1)))))
println("after: ", try Base.invokelatest(make, HT(1)) catch e; first(sprint(showerror, e), 120) end)
