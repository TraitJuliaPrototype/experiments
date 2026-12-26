"Conditions as values, combined into larger ones (as JuMP's or Symbolics' expressions)."
module B
using TraitWorld
@enforce_fully_typed @trait_module
export Cond, text
struct Cond
    text::String
end
text(c::Cond)::String = c.text
function Base.allunique(v::Vector{Cond})::Cond
    s = "all different:"
    for c in v
        s = s * " " * c.text
    end
    return Cond(s)
end
Base.:(!)(c::Cond)::Cond = Cond("not " * c.text)
end
