# The time of the joins on plain types, and of an inference-heavy load, in one process.     ARGS[1]: the arm's name
nums = Any[Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, Bool, Float16, Float32, Float64, BigInt, BigFloat, Rational{Int}, Complex{Float64}, Real, Integer, AbstractFloat, Number]
others = Any[Vector{Int}, Vector{Float64}, Matrix{Int}, UnitRange{Int}, AbstractArray{Int}, Tuple{Int,Float64}, Tuple{Int,Int}, Tuple{String,Int,Float64}, @NamedTuple{a::Int}, @NamedTuple{a::Float64}, Pair{Int,Int}, Dict{Int,Int}, String, Nothing, Union{Int,Nothing}, Type{Int}]
go(ts, n) = (c = 0; for _ in 1:n, a in ts, b in ts; c += typejoin(a, b) === Any; end; c)
eqs(ts, n) = (c = 0; for _ in 1:n, a in ts, b in ts; c += a == b; end; c)
ns(f, ts, n) = (f(ts, 1); round(minimum(@elapsed(f(ts, n)) for _ in 1:20) / (n * length(ts)^2) * 1e9; digits = 1))
# the load: every method of LinearAlgebra and of Base's sort, broadcast and strings inferred at its own signature (cold in this process)
using LinearAlgebra
ms = Method[]; for mod in (LinearAlgebra, Base.Sort, Base.Broadcast, Base.Iterators), n in names(mod; all = true, imported = true); isdefined(mod, n) || continue; f = getglobal(mod, n); f isa Function && append!(ms, filter(m -> m.module === mod, collect(methods(f)))); end
unique!(ms); sort!(ms; by = string)
infer(ms) = (c = 0; for m in ms; try; c += length(Base.code_typed_by_type(m.sig; optimize = false)); catch; end; end; c)
infer(ms[1:2]); t = @elapsed c = infer(ms)
println(rpad(ARGS[1], 6), " typejoin, numeric types: ", ns(go, nums, 200), " ns   other types: ", ns(go, others, 100), " ns   ==: ", ns(eqs, nums, 400), " / ", ns(eqs, others, 400), " ns   inference of ", length(ms), " methods: ", round(t; digits = 2), " s (", c, ")")
