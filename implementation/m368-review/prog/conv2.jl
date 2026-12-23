using TraitWorld
@trait PP; struct A1 end; struct A2 end; @implement PP A1; @implement PP A2
const V1 = Vector{PP}; const V2 = Vector{Union{A1,PP}}; const V3 = Vector{Union{A2,PP}}
P = Tuple{Vector{T},Vector{T}} where T
for (a, b) in ((V1, V2), (V2, V1), (V2, V3)); println(a, " ", b, ": <: ", Tuple{a,b} <: P, "; intersect ", typeintersect(Tuple{a,b}, P), "; isa ", (a(), b()) isa P, "; equal ", a == b); end
s(::Vector{T}, ::Vector{T}) where {T} = "same $T"; s(::Vector, ::Vector) = "different"
for (a, b) in ((V1, V2), (V2, V1), (V2, V3)); println("run time: ", Base.invokelatest(s, a(), b()), " | compiled: ", (() -> s(a(), b()))(), " | which ", which(s, (a, b)).sig); end
println(which(copyto!, (V1, V2)).sig)
r(::MemoryRef{T}, ::MemoryRef{T}) where {T} = "same"; r(::MemoryRef, ::MemoryRef) = "different"
println(r(memoryref(V1(undef,1).ref.mem), memoryref(V2(undef,1).ref.mem)))
println("two copies: ", try copyto!(V1(undef, 1), A1[A1()]) catch e; e end)
