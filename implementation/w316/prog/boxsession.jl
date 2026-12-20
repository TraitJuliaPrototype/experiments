# w316 (open issue 316): box.jl's and split.jl's calls in a session, each inside a function: the box made where its
# operation is called, and a value of a failed member stored in a field typed by its trait and read back. Each call
# raises the member's ImplementError by the rule (traits §5.10); errors are caught and printed.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
say(xs...) = println("boxsession: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end
boxed(n) = gsz(Dynamic{Grow}(FW(n)))
say("boxed(3): ", run1(boxed, 3))
say("boxed(3) again: ", run1(boxed, 3))
field(n) = gsz(Place(FW(n)).g)
say("field(3): ", run1(field, 3))
say("the library's answer at FW{Int64}: ", let r = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
