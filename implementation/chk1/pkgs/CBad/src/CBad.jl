# chk1, gate n257: a package whose check refuses it, loaded all the same
module CBad
using TraitWorld
@warn_not_fully_typed @trait_module
export bad, fine, Vb, vb
@trait Vb begin
    vb(x::Vb)::Int = 1
end
@implement Vb Int64 begin end
function bad(x::T)::T where {T}
    return nosuch(x)
end
function fine(x::T)::T where {T}
    return x
end
end
