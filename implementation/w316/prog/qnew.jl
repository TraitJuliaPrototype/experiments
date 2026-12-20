# w316 (open issue 331): a member whose check fails, stored by `new` in a field typed by the trait (an inner constructor
# that takes any value: no method at the set is called), read back and an operation called at it. The rule (traits
# §5.10): the member's ImplementError; a session returns the member's 1.5 on `next` and on the fix.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct QPlace; g::Grow; QPlace(x) = new(x); end
function @main(args::Vector{String})::Cint
    p = QPlace(FW(length(args)))
    println(Core.stdout, gsz(p.g))
    return Cint(0)
end
