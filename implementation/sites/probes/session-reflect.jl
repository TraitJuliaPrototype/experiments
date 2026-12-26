#-- 1 a sum
1 + 1
#-- 2 a broadcast
sin.(rand(3))
#-- 3 code_typed
@code_typed sum([1, 2])
#-- 4 code_warntype
@code_warntype sum(Any[1, 2])
#-- 5 code_llvm
@code_llvm 1 + 1
#-- 6 code_native
@code_native 1 + 1
#-- 7 which
@which sum([1])
#-- 8 help
?sum
#-- 9 completions
using REPL; length(REPL.REPLCompletions.completions("Dict(1 => 2).", 13)[1])
#-- 10 completions of a call
length(REPL.REPLCompletions.completions("sum(rand(3)", 11)[1])
#-- 11 completions of a field of a call
x = (; a = 1:3); length(REPL.REPLCompletions.completions("first(x.a).", 11)[1])
#-- 12 a method error
sum("a", "b", "c")
#-- 13 return types
Base.return_types(sum, (Vector{Any},))
#-- 14 effects
Base.infer_effects(sum, (Vector{Int},))
#-- 15 exceptions
Base.infer_exception_type(sqrt, (Float64,))
#-- 16 the ir
Base.code_ircode(sum, (Vector{Int},))
#-- 17 a macro and a type
struct P{T}; x::T; end; Base.show(io::IO, p::P) = print(io, "P"); [P(1), P(2.0)]
