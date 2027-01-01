# Step 5: a generated function with a declared signature, from trait code and from fully typed code. Nothing is built
# for it; each probe prints what is said today. The generator returns a String (against the declaration) when an entry
# is no Float64. `gsum` has `@declare`, `gsum0` has none, `gann` has none but the generated method asserts its result.
using TraitWorld
module Bags
using TraitWorld
@trait_module
export Bag
@trait Bag begin
    items(b::Bag)::Tuple
end
end
using .Bags
function probe(name, ex)
    print("PROBE ", name, ": ")
    try
        v = Core.eval(Main, ex)
        println("ok ", v isa Function ? "(defined)" : repr(v))
    catch e
        e isa LoadError && (e = e.error)
        println("ERROR ", nameof(typeof(e)), ": ", join(Iterators.take(split(sprint(showerror, e), '\n'), 6), " / "))
    end
end
body(T) = all(P -> P === Float64, T.parameters) ? :(+(0.0, $([:(t[$i]) for i in 1:length(T.parameters)]...))) : :("not a number")
add(ex) = Core.eval(Bags, ex)
probe("declare gsum", :(Core.eval(Bags, :(@declare gsum(t::Tuple)::Float64)); nothing))
probe("generated method under the declaration", :(Core.eval(Bags, :(@generated gsum(t::Tuple) = Main.body(t))); nothing))
probe("generated method, no declaration", :(Core.eval(Bags, :(@generated gsum0(t::Tuple) = Main.body(t))); nothing))
probe("generated method, result annotation, no declaration", :(Core.eval(Bags, :(@generated gann(t::Tuple)::Float64 = Main.body(t))); nothing))
for (g, tag) in ((:gsum, "declared"), (:gsum0, "undeclared"), (:gann, "annotated"))
    probe("trait method calls $tag", :(Core.eval(Bags, $(QuoteNode(:($(Symbol(:use_, g))(b::Bag) = $g(items(b)) + 1.0)))); nothing))
end
struct Three; end
Bags.items(::Three) = (1.0, 2.0, 3.0)
struct Liar; end
Bags.items(::Liar) = (1, 2)
@implement Bag Three
@implement Bag Liar
for g in (:use_gsum, :use_gsum0, :use_gann)
    probe("$g at a known member", :(Bags.$g(Three())))
    probe("$g at the box", :(Bags.$g(Dynamic{Bag}(Three()))))
    probe("$g, the generator wrong for the member", :(Bags.$g(Dynamic{Bag}(Liar()))))
end
probe("plain call gsum at a wrong type", :(Bags.gsum((1, 2))))
# fully typed code
probe("fully typed, concrete tuple, declared", :(Core.eval(Bags, :(@enforce_fully_typed fc(t::NTuple{3, Float64}) = gsum(t) + 1.0)); Bags.fc((1.0, 2.0, 3.0))))
probe("fully typed, concrete tuple, undeclared", :(Core.eval(Bags, :(@enforce_fully_typed fc0(t::NTuple{3, Float64}) = gsum0(t) + 1.0)); Bags.fc0((1.0, 2.0, 3.0))))
for (g, tag) in ((:gsum, "declared"), (:gsum0, "undeclared"), (:gann, "annotated"))
    f = Symbol(:ft_, g)
    probe("fully typed at the trait, $tag, definition", :(Core.eval(Bags, $(QuoteNode(:(@enforce_fully_typed $f(b::Bag) = $g(items(b)) + 1.0)))); nothing))
    probe("fully typed at the trait, $tag, run at the box", :(Bags.$f(Dynamic{Bag}(Three()))))
    probe("fully typed at the trait, $tag, isfullytyped", :(isfullytyped(Bags.$f, Tuple{Dynamic{Bag}})))
end
