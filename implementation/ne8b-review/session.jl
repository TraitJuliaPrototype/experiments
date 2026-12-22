# ne8b-review (E-767): what Julia itself does, the engine off: a compiled call, the change, the same call.   SETTING=off
using TraitWorld
struct HT; x::Int; end
struct Foo{T<:Base.Equatable} end
struct Bx; v::Base.Equatable; Bx(x::HT) = new(x); end
f_apply(x) = try; Foo{HT}; "s"; catch; 1; end
f_new(x::HT) = try; Bx(x); "s"; catch; 1; end
f_assert(x::HT) = try; x::Base.Equatable; "s"; catch; 1; end
f_ti(x::HT) = typeintersect(HT, Base.Equatable) === Union{} ? 1 : "s"
f_tj(x::HT) = typejoin(HT, Base.Equatable) === Base.Equatable ? "s" : 1
f_isa(x::HT) = x isa Base.Equatable ? "s" : 1
@generated f_gen(x) = x <: Base.Equatable ? "s" : 1
mk(x::HT) = Foo{HT}()
f_ctor(x::HT) = try; mk(x); "made"; catch e; string(typeof(e)); end
const TBL = Ref{Any}(1)
fs = (f_apply, f_new, f_assert, f_ti, f_tj, f_isa, f_gen)
b = [f(HT(1)) for f in fs]
eval(Meta.parseall("Base.:(==)(a::HT, b::HT)::Bool = a.x == b.x; Base.hash(a::HT, h::UInt)::UInt = hash(a.x, h); @implement Base.Equatable HT"))
for (f, v) in zip(fs, b)
    now = Base.invokelatest(f, HT(1)); inf = Base.invokelatest(Base.return_types, f, (HT,))
    g = eval(:((x) -> $(Expr(:call, GlobalRef(Core, :getfield), 1:2, 1))))
    println(rpad(f, 10), " before ", repr(v), " after ", repr(now), " inferred now ", inf)
end
println("Foo{HT} now: ", try Base.invokelatest(eval, :(Foo{HT})) catch e; e end)
