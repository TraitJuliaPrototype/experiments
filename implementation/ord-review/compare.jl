# compare.jl <dir> <arm a> <arm b>: the types of rand.jl's "A" lines (each function asked first in its own copy), arm a against arm b.
rd(d, a) = (o = Dict{String,String}(); for f in readdir(d; join = true); (startswith(basename(f), a * "-") && !endswith(f, ".err")) || continue; for l in eachline(f); startswith(l, "A ") || continue; m = match(r"^A (\d+ \(\d+, \".*\", (?:true|false)\)) (.*)$", l); o[m[1]] = m[2]; end; end; o)
d, a, b = ARGS; A = rd(d, a); B = rd(d, b); t(s) = try Core.eval(Main, Meta.parse(s)) catch; nothing end
strip_(D) = a[end-3:end] == b[end-3:end] ? D : Dict(replace(k, ", true)" => ", false)") => v for (k, v) in D)
A = strip_(A); B = strip_(B); c = Dict{String,Int}(); ex = Dict{String,Vector{String}}()
for (k, x) in A; haskey(B, k) || continue; y = B[k]; X, Y = t(x), t(y)
    r = x == y || (X !== nothing && Y !== nothing && X == Y) ? "equal" : X === nothing || Y === nothing ? "?" : Y <: X ? "b narrower" : X <: Y ? "b wider" : "neither"
    c[r] = get(c, r, 0) + 1; push!(get!(Vector{String}, ex, r), "$k   a: $x   b: $y"); end
println("a=$a b=$b  ", join(sort!(["$k $v" for (k, v) in c]), ", "))
for r in ("b wider", "neither"); for l in sort!(get(ex, r, String[]))[1:min(end, 6)]; println("   $r: ", first(l, 300)); end; end
