# m391: plain Julia, no trait: a package that compiles for some seconds while it precompiles
module PV
for k in 1:400
    f = Symbol(:f, k)
    @eval $f(x) = (d = Dict{Int,Any}(); for i in 1:x; d[i + $k] = string(i, "/", $k); end; join(sort!([String(v) for v in values(d)]), ","))
    @eval const $(Symbol(:V, k)) = $f(3)
end
end
