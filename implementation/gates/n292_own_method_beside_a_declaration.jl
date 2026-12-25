# Gate (stage decl, E-985, finding 883; traits §6.8): Julia declares a part of what its functions take (`copy(::AbstractArray)`, `haskey(::IO, ::Any)`,
# `convert(::Type{T}, ::T)`): a package's own method beside that part is accepted, and a call of it runs it; within the part its result is held to the
# declared one; to a package's function only its owner adds a form of call. (../decl/declared.jl, H.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n292_own_method_beside_a_declaration.jl
using TraitWorld
include("../decl/pairs.jl")
own(body, dep = "") = verdict(rand(10^6:10^7), (; body = "export No\nstruct No; a::Int; end\n" * body, dep, plain = ""))
for (body, dep, text) in (("Base.string(x::No)::Int = 1", "", "AbstractString"),
                          ("D.far(x::No, i::Int)::Int = 1", "export far\nfunction far end\n@declare far(::Int)::Int\nfar(x::Int)::Int = x", "lies in no declared signature"))
    v, why = own(body, dep)
    v !== :pass && contains(why, text) || (println("FAIL ", body, ": ", v, " ", first(why, 400)); exit(1))
end
pairs_gate("n292_own_method_beside_a_declaration", r"^H:")
