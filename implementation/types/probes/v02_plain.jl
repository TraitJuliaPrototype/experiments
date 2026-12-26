# V02: P23's methods in plain Julia, the bound an abstract type.
const U = Union{Int, Float64}
keep(v::Vector{T}) where {T <: Real} = (w = [v[1]]; for i in 2:length(v); push!(w, v[i]); end; w)
pick(a::T, b::T) where {T <: Real} = a + b
viapick(v::Vector{T}) where {T <: Real} = pick(v[1], v[2])
same(v::Vector{T}) where {T <: Real} = typeof(v[1]) === T
dict1(v::Vector{T}) where {T <: Real} = (d = Dict(v[1] => 1); d[v[2]] = 2; d)
show1(l, f) = println(rpad(l, 40), " => ", try repr(f()) catch e; "RAISES " * first(sprint(showerror, e), 120) end)
show1("keep(U[1, 2.0])", () -> keep(U[1, 2.0]))
show1("keep(U[1, 2.5])", () -> keep(U[1, 2.5]))
show1("keep(U[0.5, 2^60+1])[2] == 2^60+1", () -> keep(U[0.5, 2^60 + 1])[2] == 2^60 + 1)
show1("keep(Real[1, 2.5])", () -> keep(Real[1, 2.5]))
show1("viapick(U[1, 2.0])", () -> viapick(U[1, 2.0]))
show1("same(U[1, 2.0])", () -> same(U[1, 2.0]))
show1("dict1(U[1, 2.0])", () -> dict1(U[1, 2.0]))
for V in (Union{Int, Float64}, Union{Float32, Float64}, Union{Int8, Int16}, Union{Int8, Float64}, Union{Bool, Int}, Union{Int, BigInt})
    show1("zero($V)", () -> zero(V)); show1("one($V)", () -> one(V))
end
show1("eltype(Union{Vector{Int},Vector{Float64}})", () -> eltype(Union{Vector{Int}, Vector{Float64}}))
