# The setting "mixed" (E-998), as a prelude under --compile-by-facts=all: the session's own code (Main) plain, every package that is loaded
# compiled by facts, Base's and the standard library's methods as the code that reaches them.   julia --compile-by-facts=all -L mixed.jl ...
ccall(:jl_set_module_facts_never, Cvoid, (Any,), Main)
module Mixed
const SEEN = Ref(length(Base.loaded_modules_order))
function mark(m::Module)
    ccall(:jl_set_module_facts, Cvoid, (Any, Cint), m, 1)
    for n in names(m; all = true, imported = false)
        isdefined(m, n) || continue
        s = getglobal(m, n)
        s isa Module && s !== m && parentmodule(s) === m && mark(s)
    end
end
function new(_)
    o = Base.loaded_modules_order
    while SEEN[] < length(o); SEEN[] += 1; ccall(:jl_get_module_facts, Cint, (Any,), o[SEEN[]]) == 0 && mark(o[SEEN[]]); end
end
push!(Base.package_callbacks, new)
end
