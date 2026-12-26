using TraitWorld
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8)::Int = s.x
struct Holder; io::IO; end
function (@main)(args::Vector{String})
    h = Holder(isempty(args) ? stdout : S(length(args)))
    write(h.io, 0x41); println(stdout, "ok"); return 0
end
