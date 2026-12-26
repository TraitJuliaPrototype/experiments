# inimage.jl <package>: what the package's image holds, by the module of the method and, for the compiler's, by the interpreter in the signature; again: the system image has code of the same instance too.
const before = Base.IdSet{Core.CodeInstance}(); Base.visit(Core.methodtable) do m; m isa Method || return; for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache; while true; push!(before, c); isdefined(c, :next) || break; c = c.next; end; end; end
T = @elapsed Core.eval(Main, :(import $(Symbol(ARGS[1])))); const Cm = Base.Compiler
img(x) = Int(ccall(:jl_object_in_image, UInt8, (Any,), x)); world = unsafe_load(cglobal(:jl_typeinf_world, UInt)); d = Dict{String,Vector{Int}}()
root(m) = (while true; m === Cm && return "the compiler"; p = parentmodule(m); p === m && return string(m); p === Main && return string(m); m = p; end)
Base.visit(Core.methodtable) do m; m isa Method || return; for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache; had = false; new = Core.CodeInstance[]
    while true; img(c) == 1 && (c in before ? (had = true) : push!(new, c)); isdefined(c, :next) || break; c = c.next; end
    for c in new; r = root(m.module); s = string(mi.specTypes); k = r == "the compiler" ? (occursin("REPLInterpreter", s) ? "the compiler, for REPL's interpreter" : occursin("NativeInterpreter", s) ? "the compiler, for Julia's" : occursin("AbstractInterpreter", s) ? "the compiler, unknown interpreter" : "the compiler, no interpreter") : r
        had && (k *= ", again"); v = get!(d, k, [0, 0, 0]); v[1] += 1; v[2] += c.invoke != C_NULL; c.inferred isa String && (v[3] += sizeof(c.inferred)); end; end; end
println("IMAGE of ", ARGS[1], ", loaded in ", round(1e3T; digits = 1), " ms: pieces, run, bytes of inferred code"); for (k, v) in sort!(collect(d); by = x -> -x[2][1]); println("   ", v[1], "\t", v[2], "\t", v[3], "\t", k); end
