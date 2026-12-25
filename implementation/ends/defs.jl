# defs.jl [packages]: the time of definitions in one process, medians. Plain methods; memberships of new types in a set of one's own, plain
# and with a parameter, a member of a family's bound; with the packages named loaded first.
for p in ARGS; Core.eval(Main, Meta.parse("using $p")); end
med(v) = sort(v)[(end + 1) ÷ 2]; N = 400
t = Float64[]; for i in 1:N; ex = Meta.parse("pf$i(x::Int, y::Vector{T}) where {T} = x"); push!(t, @elapsed Core.eval(Main, ex)); end; println("a plain function with a variable        ", round(1e6 * med(t); digits = 1), " us")
t = Float64[]; for i in 1:N; ex = Meta.parse("struct PS$i end"); Core.eval(Main, ex); ex = Meta.parse("Base.convert(::Type{PS$i}, x::Int) = PS$i()"); push!(t, @elapsed Core.eval(Main, ex)); end; println("a method of convert                     ", round(1e6 * med(t); digits = 1), " us")
if isdefined(Main, :TraitWorld)
    for s in ("@trait MX", "@trait MP{A}", "@trait MC", "@trait MF", "@implement MF Vector{T} where {T<:MC}"); Core.eval(Main, Meta.parse(s)); end
    for (n, f) in (("@implement of a set", i -> "@implement MX S1_$i"), ("@implement of a set with a parameter", i -> "@implement MP{Int} S2_$i"), ("@implement of a family's bound", i -> "@implement MC S3_$i"))
        k = f(0)[end-2]; t = Float64[]
        for i in 1:60; Core.eval(Main, Meta.parse("struct S$(k)_$i end")); ex = Meta.parse(f(i)); push!(t, @elapsed Core.eval(Main, ex)); end
        println(rpad(n, 40), round(1e3 * med(t[11:end]); digits = 3), " ms")
    end
end
