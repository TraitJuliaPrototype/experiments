# `typejoin` of every pair of the types named in Base, to be compared between builds.   pairs.jl names <file> | pairs.jl joins <names> <file> | pairs.jl compare <names> <file of v1.13.2> <file>
all_types() = (d = Dict{String,Any}(); for n in names(Base; all = true); isdefined(Base, n) || continue; x = getglobal(Base, n); x isa Type && !startswith(string(n), "#") && (d[string(n)] = x); end; d)
if ARGS[1] == "names"
    write(ARGS[2], join((k * "\t" * string(v) for (k, v) in sort!(collect(all_types()); by = first)), "\n"))
elseif ARGS[1] == "joins"
    d = all_types(); ts = Any[d[first(split(l, '\t'))] for l in eachline(ARGS[2])]; seen = IdDict{Any,UInt64}()
    code(x) = get!(() -> hash(string(x)), seen, x)
    join1(a, b) = try; Base.typejoin(a, b); catch e; typeof(e); end
    m = [code(join1(a, b)) for a in ts, b in ts]; write(ARGS[3], m); println(length(ts), " types, ", length(m), " pairs")
    R = Base.ReinterpretArray
    for (a, b) in ((Base.StridedReinterpretArray, Base.NonReshapedReinterpretArray), (Base.StridedReinterpretArray, R), (Base.StridedReinterpretArray, Base.ReshapedReinterpretArray)); println("  ", a <: R, " ", join1(a, b)); end
else
    ns = collect(eachline(ARGS[2])); n = length(ns); rd(f) = reshape(reinterpret(UInt64, read(f)), n, n); x, y = rd(ARGS[3]), rd(ARGS[4])
    bad = findall(x .!= y); println(n * n, " pairs of ", n, " types, differing: ", length(bad)); for c in first(bad, 8); println("   ", ns[c[1]], " | ", ns[c[2]]); end
end
