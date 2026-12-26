# n351 (finding 1020; stage turn): the library's load ends none of the compiler's code. The library's check adds an interpreter, with methods of the compiler's functions
# at it; inference follows no call of the compiler's at an interpreter of unknown type (`at_interp`), so no code of the compiler's rests on there being none, and the first inference after the
# load compiles nothing again. Fails where it follows one (3,602 pieces ended, the next inference 7.3 s).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n351_load_keeps_the_compilers_code.jl
const Cm = Base.Compiler
incomp(m::Module) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
code = Core.CodeInstance[]
Base.visit(Core.methodtable) do m
    m isa Method && incomp(m.module) || return
    for mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache
        while true; ci.max_world == typemax(UInt) && push!(code, ci); isdefined(ci, :next) || break; ci = ci.next; end; end
end
using TraitWorld
ended = [ci for ci in code if ci.max_world != typemax(UInt)]
println("pieces of the compiler's code that the load ended: ", length(ended), " of ", length(code)); foreach(ci -> println("   ", ci.def), first(ended, 10))
isempty(ended) ? println("n351_load_keeps_the_compilers_code: OK") : (println("n351_load_keeps_the_compilers_code: FAILED"); exit(1))
