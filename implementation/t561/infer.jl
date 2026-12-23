# t561 (E-933): one set of method instances inferred and optimized again, each alone, its callees from the cache: the ones the loads bring, or every eighth of Base's image.
#     infer.jl <package | Base> <run 0|1>       (perf counts the process; run 0 is all but the inference)
#     infer.jl <package | Base> types <file>    each instance's kept result, error and effects, for comparison between builds
const PKG = ARGS[1]; PKG == "Base" || @eval using $(Symbol(PKG))
const C = Base.Compiler; const all_ = Core.MethodInstance[]
see(mi) = isdefined(mi, :cache) && push!(all_, mi)
Base.visit(Core.methodtable) do m
    r = Base.moduleroot(m.module)
    inC(m) = (x = m; while true; x === C && return true; p = parentmodule(x); p === x && return false; x = p; end)
    !inC(m.module) && (r === Base || r === Core) == (PKG == "Base") || return   # (never the compiler's own code, which differs between the builds)
    s = m.specializations; s isa Core.SimpleVector ? foreach(x -> x isa Core.MethodInstance && see(x), s) : see(s)
end
key(mi) = string(mi.def.module, '|', mi.def.name, '|', mi.def.line, '|', mi.specTypes)
if ARGS[2] == "types"
    open(ARGS[3], "w") do io
        for l in sort!([(ci = mi.cache; string(key(mi), '\t', ci.rettype, '\t', isdefined(ci, :exctype) ? ci.exctype : "", '\t', string(C.decode_effects(ci.ipo_purity_bits)))) for mi in all_]); println(io, replace(l, '\n' => ' ')); end
    end
    println(PKG, ": ", length(all_), " instances"); exit()
end
ks = [(k = key(mi); (hash(k), k, mi)) for mi in all_]; sort!(ks; by = x -> x[2]); PKG == "Base" && filter!(x -> x[1] % 8 == 0, ks)
const world = Base.get_world_counter()
one(mi) = try C.typeinf_frame(C.NativeInterpreter(world), mi, true) !== nothing catch; false end
one(ks[1][3]); foreach(x -> one(x[3]), ks[1:200])
n = 0; ARGS[2] == "1" && for x in ks; global n += one(x[3]); end
println(PKG, ": ", length(ks), " instances, inferred ", n)
