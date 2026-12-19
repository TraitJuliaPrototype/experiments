# w197-review: box.jl's and split.jl's calls in a session, each inside a function, with its typed code: where the box is
# made in the same function as the operation's call (box.jl's main), and where a value of a failed member is stored in a
# field typed by its trait and read back (split.jl's main). Errors are caught and printed.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
say(xs...) = println("boxsession2: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end
typed(f, T) = first(replace(string(code_typed(f, T)[1]), '\n' => ' ', r"\s+" => ' '), 700)
boxed(n) = gsz(Dynamic{Grow}(FW(n)))            # box.jl's main: the box made where the call is
say("boxed(3): ", run1(boxed, 3))
say("typed boxed(::Int): ", typed(boxed, (Int,)))
field(n) = gsz(Place(FW(n)).g)                   # split.jl's main: the value stored in a field typed by the trait
say("field(3): ", run1(field, 3))
say("typed field(::Int): ", typed(field, (Int,)))
say("the library's answer at FW{Int64}: ", let r = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
