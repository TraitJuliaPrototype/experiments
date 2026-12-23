# E-942 (c): what the report says over everything loaded, and what it had to look at. The packages' own builds and loads
# print what they say; this asks again over every function with a method at a trait.
#     julia --project=<port> all.jl <package>...
using TraitWorld
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
Base.invokelatest() do
    T = TraitWorld; w = Base.get_world_counter()
    byf = IdDict{Any,Any}(); n = 0
    for m in Base.MethodList(Core.methodtable)
        n += 1; ft = T._function_type(m)
        (ft === nothing || isempty(T._methods_at_sets(ft))) && continue
        push!(get!(() -> Method[], byf, (Base.unwrap_unionall(ft)::DataType).name), m)
    end
    # (all constructors share one name, and `_twins_of` answers for one type's: asked at each method's own)
    twin = IdDict{Method,Any}()
    for ms in values(byf), m in ms, t in T._twins_of(T._function_type(m)); twin[t.u] = t; end
    said = Set{Tuple{Method,Method}}(); out = String[]
    for ms in values(byf), m in ms, r in T._named_parts_of(m, w)
        (r.m, r.u) in said && continue
        push!(said, (r.m, r.u)); push!(out, T._named_part_text(r))
    end
    println("library ", pathof(T), "; methods ", n, ", functions with a method at a trait ", length(byf), ", their methods ", sum(length, values(byf); init = 0),
            ", methods with a closed twin ", length(twin), ", messages ", length(out))
    foreach(s -> println("    ", s), sort!(out))
    for u in keys(twin); println("    twin: ", u.module, " ", T._callform(u.sig), " ", basename(string(u.file)), ":", u.line); end
end
