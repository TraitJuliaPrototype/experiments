# FT-6b's merge: the library's verify.jl case `passed9` (compiler §7.6, C-181): a function kept in a field typed
# `Function`, narrowed by `::F9b` and passed to a place typed `F9b`. Prints the members the closed check lists and the
# places and flows that reach F9b. julia --project=TraitWorld c181_passed9.jl
using TraitWorld
Base.include(Main, joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "Compiler.jl"))
const _CC = Main.Compiler
function _closed_members(f, args)
    world = Base.get_world_counter()
    mi = _CC.specialize_method(Base._methods_by_ftype(Base.signature_type(f, args), 1, world)[1])
    res = _CC.closed_check(Any[mi], world, TraitWorld._build_base())
    return res
end
const F9a = Callable{Tuple{Float64}, Float64}
const F9b = Callable{Tuple{Int}, Int}
sig9a(f::Callable{Tuple{Float64}, Float64}, x::Float64) = compiled_for(f)(x)
sig9b(f::Callable{Tuple{Int}, Int}, x::Int) = compiled_for(f)(x)
double9(x::Float64) = 2x
triple9(x::Int) = 3x
struct Holder9; f::Function; end
@noinline keep9(h::Holder9) = h
passed9(n::Int) = sig9a(F9a[double9][1], Float64(n)) + sig9b(keep9(Holder9(triple9)).f::F9b, n)
res = _closed_members(passed9, (Int,))
println("errors: ", count(e -> !e[1], res[1]))
for (X, ms) in res[3]; println("members ", X, " => ", ms); end
println("--- with closed_inputs_differ off")
@eval _CC closed_inputs_differ(@nospecialize(Q), @nospecialize(p)) = false
res = _closed_members(passed9, (Int,))
println("errors: ", count(e -> !e[1], res[1]))
for (X, ms) in res[3]; println("members ", X, " => ", ms); end
