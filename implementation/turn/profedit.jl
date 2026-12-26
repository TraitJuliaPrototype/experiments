# where an edit's time goes (finding 1026): sortedit.jl's module; the profile of its end and of a third edit, by self time and with callees, C frames too, and the time compiling
using TraitWorld, Profile
r1(x) = round(x; digits = 2)
function prof(f, name; n = 70)
    Profile.init(n = 10^8, delay = 0.002); Profile.clear()
    s = @timed Profile.@profile f()
    println("== ", name, ": ", r1(s.time), " s, compiling ", r1(s.compile_time), " s, collecting ", r1(s.gctime), " s, ", r1(s.bytes / 2^30), " GB")
    for (sortedby, minc) in ((:overhead, 1), (:count, 1))
        buf = IOBuffer(); Profile.print(IOContext(buf, :displaysize => (10^6, 200)); format = :flat, sortedby, C = true, mincount = 20)
        ls = filter(l -> !occursin(r"juliasrc/(interpreter|toplevel|jlapi)|libc.so|client.jl|loading.jl|\?\?\?", l), split(String(take!(buf)), '\n'))
        println("-- by ", sortedby); foreach(l -> println(first(l, 190)), last(ls, sortedby === :overhead ? n : 2n))
    end
end
prof("the module's end") do; @eval module S; using TraitWorld; @enforce_fully_typed @trait_module; export g; (g(v::Vector{K})::Vector{K}) where {K} = sort(v); end; end
edit(i) = (n = Symbol(:No, i); @eval(struct $n; x::Int; end); @elapsed @eval Base.isless(a::$n, b::$n)::Bool = a.x < b.x)
for i in 1:2; println("edit $i: ", r1(edit(i)), " s"); end
prof(() -> edit(3), "edit 3")
