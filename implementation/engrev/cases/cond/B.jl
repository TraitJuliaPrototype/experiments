"Conditions as values, combined into larger ones (as JuMP's or Symbolics' expressions)."
module B
using TraitWorld
@enforce_fully_typed @trait_module
export Cond, text
struct Cond
    text::String
end
text(c::Cond)::String = c.text
function Base.any(f::Function, v::Vector{Cond})::Cond
    s = "any of"
    for c in v
        s = s * " " * c.text
    end
    return Cond(s)
end
end
