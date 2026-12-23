# m510-review: the machine code of the loop of cost.jl, and its time where it is compiled several times (other addresses).   eqcode.jl
using InteractiveUtils
for k in 1:6
    @eval @noinline $(Symbol(:eq, k))(v, x) = (k = 0; for y in v; k += y === x; end; k)
end
const EV = Any[i % 3 == 0 ? 1 : 2.5 for i in 1:100000]
fs = [getfield(Main, Symbol(:eq, k)) for k in 1:6]
b(f) = (f(EV, 1); minimum(@elapsed(f(EV, 1)) for _ in 1:40) / 1e5 * 1e9)
println([round(Base.invokelatest(b, f), digits = 2) for f in fs], " ns")
s = sprint(io -> code_native(io, eq1, (Vector{Any}, Int); debuginfo = :none)); println("native lines ", count(==('\n'), s), " hash ", hash(replace(s, r"\d{4,}|_\d+" => "N")))
write(ENV["EQ_OUT"], replace(s, r"_\d+" => "_N"))
