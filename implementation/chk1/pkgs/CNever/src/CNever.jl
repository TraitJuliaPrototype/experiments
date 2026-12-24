# chk1, gate n257: a package that declares, and that no check read
module CNever
using TraitWorld
@trait_module
export Vc, vc, some
@trait Vc begin
    vc(x::Vc)::Int = 1
end
@implement Vc Int64 begin end
function some(x::T)::T where {T}
    return x
end
end
