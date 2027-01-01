# Step 5, second part: concrete values, a generated function at the trait value itself, and the non-generated twin of
# the declared signature.
include(joinpath(@__DIR__, "gen.jl"))
println("---- gen2")
call(f, args...) = Base.invokelatest(getfield(Bags, f), args...)
probe("fully typed, concrete, declared: define", :(Core.eval(Bags, :(@enforce_fully_typed fd(t::NTuple{3, Float64}) = gsum(t) + 1.0)); nothing))
probe("fully typed, concrete, declared: run", :(call(:fd, (1.0, 2.0, 3.0))))
probe("fully typed, concrete, undeclared: define", :(Core.eval(Bags, :(@enforce_fully_typed fd0(t::NTuple{3, Float64}) = gsum0(t) + 1.0)); nothing))
probe("fully typed, concrete, undeclared: run", :(call(:fd0, (1.0, 2.0, 3.0))))
probe("fully typed, concrete, generator wrong", :(Core.eval(Bags, :(@enforce_fully_typed fw(t::NTuple{2, Int}) = gsum(t))); nothing))
probe("fully typed, concrete, generator wrong: run", :(call(:fw, (1, 2))))
probe("report at the box", :(fully_typed(Bags.ft_gsum, Tuple{Dynamic{Bag}})))
# the items declared concrete: the generated function is then at a concrete type behind the trait
Core.eval(Bags, :(@trait Bag3 begin
    three(b::Bag3)::NTuple{3, Float64}
end))
struct T3; end
Core.eval(Bags, :(three(::Main.T3) = (1.0, 2.0, 3.0)))
Core.eval(Main, :(@implement Bags.Bag3 T3))
probe("concrete operation result, fully typed: define", :(Core.eval(Bags, :(@enforce_fully_typed f3(b::Bag3) = gsum(three(b)) + 1.0)); nothing))
probe("concrete operation result, fully typed: run at the box", :(call(:f3, Dynamic{Bags.Bag3}(T3()))))
probe("concrete operation result, report", :(fully_typed(Bags.f3, Tuple{Dynamic{Bags.Bag3}})))
# a generated function at the value known by its trait
probe("declare at the trait", :(Core.eval(Bags, :(@declare gname(b::Bag)::String)); nothing))
probe("generated at the trait", :(Core.eval(Bags, :(@generated gname(b) = string(b))); nothing))
probe("trait method calls it: define", :(Core.eval(Bags, :(uname(b::Bag) = gname(b))); nothing))
probe("trait method calls it: at the box", :(call(:uname, Dynamic{Bag}(Three()))))
probe("fully typed caller of it: define", :(Core.eval(Bags, :(@enforce_fully_typed fname(b::Bag) = gname(b))); nothing))
probe("fully typed caller of it: run", :(call(:fname, Dynamic{Bag}(Three()))))
probe("generated at the trait, no declaration: define", :(Core.eval(Bags, :(@generated gname0(b) = string(b))); Core.eval(Bags, :(uname0(b::Bag) = gname0(b))); nothing))
probe("generated at the trait, no declaration: at the box", :(call(:uname0, Dynamic{Bag}(Three()))))
# the twin that is not generated: what the declaration checks there
probe("not generated, wrong result under the declaration: define", :(Core.eval(Bags, :(@declare hsum(t::Tuple)::Float64)); Core.eval(Bags, :(hsum(t::Tuple) = "not a number")); nothing))
