# Type{T} and the kinds, plain Julia: U == T, U isa Type{T}, and U is of another kind than T
const T0 = Tuple{Int}; const U0 = Tuple{S} where S<:Int
const T1 = Vector{Int}; const U1 = Vector{S} where Int<:S<:Int
show1(n, x) = println(rpad(n, 58), x)
try1(f, a...) = try; repr(Base.invokelatest(f, a...)); catch e; string("raises ", typeof(e)); end
println("Julia ", VERSION)
for (n, T, U) in (("Tuple{Int}", T0, U0), ("Vector{Int}", T1, U1))
  println("-- ", n, " and ", U)
  show1("U == T, U isa Type{T}, typeof(U)", (U == T, U isa Type{T}, typeof(U)))
  show1("Type{T} <: DataType", Type{T} <: DataType)
  @eval begin
    isdt(x::Type{$T}) = x isa DataType
    nm(x::Type{$T}) = x.name
    @noinline k(::DataType) = :DataType; @noinline k(::UnionAll) = :UnionAll
    dis(x::Type{$T}) = k(x)
    box(x::Type{$T}) = Base.inferencebarrier(k)(x)
  end
  for f in (isdt, dis, box, nm)
    show1(string(f, "(U): inferred ", Base.infer_return_type(f, (Type{T},)), ", called"), try1(f, U))
  end
  show1("isdt at U through a call site that knows Type{T} only", try1(eval(:(r -> (x = r[]; x isa Type{$T} ? (x isa DataType, isdt(x), dis(x)) : :no))), Ref{Any}(U)))
end
