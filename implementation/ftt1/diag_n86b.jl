# FT-T1: rule 10's walk at the meeting of `convert(::Type{T}, a::AbstractArray) where T<:Array` with the identity
using TraitWorld
const TW = TraitWorld
m = which(convert, Tuple{Type{Vector{Int}}, AbstractArray})
e = TW._entries(convert)[1]
s = typeintersect(m.sig, e[1]); println("meeting: ", s); flush(stdout)
cs = TW.check_signature(m; sig = s); println("check signature: ", cs.sig); flush(stdout)
for p in Base.unwrap_unionall(cs.sig).parameters
    println("  ", p, " ", typeof(p), " ", p isa DataType ? (p.name, isabstracttype(p), supertype(p)) : ""); flush(stdout)
end
rr = Any[]
TW._check_methods(Method[m]; root = Base, css = TW.CheckSignature[cs], ats = Any[s], tags = Any[1], results = rr, boundary = false)
println("rows: ", length(rr)); flush(stdout)
for r in rr
    println("  row: ", typeof.(r)); flush(stdout)
    println("  ", r[2], " => ", r[3]); flush(stdout)
end
