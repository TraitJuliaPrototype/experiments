# bound.jl: loaded first (PATCH): the compiler of this session with the bound on nested inferences of the other policy at BOUND (4 is the build's own), and each answer the bound
# gives printed. Nothing else changes: `typeinf_other_policy` and `const_prop_other_policy` evaluated again from the tree's source, and set as the runtime's inference.
let CC = Base.Compiler, b = parse(Int, get(ENV, "BOUND", "4"))
    s = read(joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "facts.jl"), String)
    fun(n) = (i = first(findfirst("function $n(", s)); s[i:first(findnext("\nend\n", s, i))+3])
    Core.eval(CC, :(at_bound(mi, sv) = (println(Core.stdout, "   AT THE BOUND ", mi.specTypes, "  called from ", frame_instance(sv).specTypes); true)))
    Core.eval(CC, Meta.parse(replace(fun("typeinf_other_policy"), "interp.crossings >= MAX_POLICY_CROSSINGS &&" => "interp.crossings >= $b && at_bound(mi, caller) &&")))
    Core.eval(CC, Meta.parse(replace(fun("const_prop_other_policy"), "MAX_POLICY_CROSSINGS" => "$b")))
end
ccall(:jl_set_typeinf_func, Cvoid, (Any,), Base.Compiler.typeinf_ext_toplevel)
