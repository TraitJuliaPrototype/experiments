# Step 5, third part: what the bounds check says of a generated function at the value known by its trait.
using TraitWorld
module Bags
using TraitWorld
@trait_module
export Bag
@trait Bag begin
    size1(b::Bag)::Int
end
end
using .Bags
function probe(name, ex)
    print("PROBE ", name, ": ")
    try
        v = Core.eval(Main, ex)
        println("ok ", v isa Function ? "(defined)" : repr(v))
    catch e
        println("ERROR ", nameof(typeof(e)), ": ", join(Iterators.take(split(sprint(showerror, e), '\n'), 8), " / "))
    end
end
add(q) = :(Core.eval(Bags, $(QuoteNode(q))); nothing)
call(f, args...) = Base.invokelatest(getfield(Bags, f), args...)
struct A; x::Int; end
struct B; end
Bags.size1(a::A) = a.x
Bags.size1(::B) = 0
@implement Bag A
@implement Bag B
probe("control: a plain method using a field no trait declares", add(:(bad(b::Bag) = b.x + 1)))
probe("generated that reads a field of one member: define", add(:(@generated gx(b) = :(b.x))))
probe("its caller at the trait: define", add(:(ux(b::Bag) = gx(b) + 1)))
probe("at the box of the member that has it", :(call(:ux, Dynamic{Bag}(A(1)))))
probe("at the member itself that has none", :(call(:ux, B())))
probe("fully typed caller: define", add(:(@enforce_fully_typed fx(b::Bag) = gx(b) + 1)))
probe("declared String, generator returns an Int: define", add(:(@declare gn(b::Bag)::String)))
probe("... the generated method", add(:(@generated gn(b) = 42)))
probe("... plain trait method calls it", add(:(un(b::Bag) = gn(b))))
probe("... run at the box", :(call(:un, Dynamic{Bag}(A(1)))))
probe("... fully typed trait method calls it", add(:(@enforce_fully_typed fn(b::Bag) = gn(b))))
probe("... run at the box", :(call(:fn, Dynamic{Bag}(A(1)))))
probe("... run at a member", :(call(:fn, A(1))))
println("---- the twin that is not generated, and a generator that is wrong for one member only")
probe("declared String, plain method returns an Int: define", add(:(@declare pn(b::Bag)::String)))
probe("... the method", add(:(pn(b) = 42)))
probe("... fully typed caller that uses the String", add(:(@enforce_fully_typed fp(b::Bag) = ncodeunits(pn(b)))))
probe("... run at the box", :(call(:fp, Dynamic{Bag}(A(1)))))
probe("declare", add(:(@declare gm(b::Bag)::String)))
probe("generated, wrong for the member B only: define", add(:(@generated gm(b) = b === Main.B ? 42 : "fine")))
probe("... fully typed caller that uses the String: define", add(:(@enforce_fully_typed fm(b::Bag) = ncodeunits(gm(b)))))
probe("... run at A in the box", :(call(:fm, Dynamic{Bag}(A(1)))))
probe("... run at B in the box", :(call(:fm, Dynamic{Bag}(B()))))
probe("... run at B", :(call(:fm, B())))
probe("... report at B", :(fully_typed(Bags.fm, Tuple{Main.B})))
