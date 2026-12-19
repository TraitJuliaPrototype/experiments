# w198-review: the supertraits of every set the ports declare (TraitCSV, TraitTables, TraitDifferentialEquations and its
# libraries): whether any reaches one of Base's sets whose contract is the declared signatures that name them
# (`Equatable`, `BoolLike`), directly or through `IntegerLike`, `FloatLike` or another trait. Lines `portsupers: …`.
using TraitWorld, TraitCSV, TraitTables, TraitDifferentialEquations
const TW = TraitWorld
isset(x) = x isa Type && (u = Base.unwrap_unionall(x); u isa DataType && ccall(:jl_is_open_set, Cint, (Any,), u) != 0)
sets = Any[]; seen = Set{Module}()
function walk(M::Module)
    M in seen && return; push!(seen, M)
    for n in names(M; all = true)
        isdefined(M, n) || continue
        x = try getglobal(M, n) catch; continue end
        if x isa Module && parentmodule(x) === M && x !== M
            walk(x)
        elseif isset(x)
            w = (Base.unwrap_unionall(x)::DataType).name.wrapper
            r = Base.moduleroot(Base.unwrap_unionall(w).name.module)
            (r in (Core, Base, TW) || any(y -> y === w, sets)) || push!(sets, w)
        end
    end
end
foreach(walk, Base.loaded_modules_array())
declared = (Base.Equatable, Base.BoolLike)
function supers_closure(X, acc = Any[])
    c = TW.contract(X)
    c === nothing && return acc
    for s in c.supers
        b = try TW.bare(s isa Type ? s : continue) catch; continue end
        any(y -> y === b, acc) && continue
        push!(acc, b); supers_closure(b, acc)
    end
    return acc
end
n = 0
for X in sets
    s = supers_closure(X)
    hit = [d for d in s if any(y -> y === d, declared)]
    global n += !isempty(hit)
    println("portsupers: ", X, " (", Base.unwrap_unionall(X).name.module, "): supertraits ", isempty(s) ? "none" : join(string.(s), ", "),
            isempty(hit) ? "" : "  <-- reaches " * join(string.(hit), ", "))
end
println("portsupers: ", length(sets), " sets of the ports; ", n, " reach a set whose contract is Base's declared signatures")
