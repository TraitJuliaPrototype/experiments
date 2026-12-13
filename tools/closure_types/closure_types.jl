# closure_types: closures of a library specialized once per captured type value (the pattern of E-591's attribution,
# FT-T2). A closure that captures a type value (`tt = Tuple{F, c...}; any(e -> f(e, tt), es)`) has a type parameterized
# by `Type{tt}`, so a higher-order function it is passed to (`any`, `all`, `findfirst`, …) is compiled again for every
# distinct value. In code that runs at every call a check meets, that compiling is most of the code's cost.
#     julia --project=<env> closure_types.jl <package> <module> [library = TraitWorld]
# Runs the package check of <module> once (TraitWorld.check_fully_typed(M; own = true)), then counts, for each closure
# type defined in the library with a parameter `Type{…}`, its distinct instances held by some method's specializations.
pkg, modname = ARGS[1], ARGS[2]
libname = length(ARGS) >= 3 ? ARGS[3] : "TraitWorld"
using TraitWorld
@eval using $(Symbol(pkg))
P = getfield(@__MODULE__, Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? P : getfield(P, Symbol(modname))
lib = getfield(@__MODULE__, Symbol(libname))
println("closure_types: ", M, " checked; library ", lib, "; julia ", Base.GIT_VERSION_INFO.commit_short, "; ",
        readchomp(`git -C $(dirname(dirname(pathof(lib)))) rev-parse --short HEAD`))
t = @elapsed TraitWorld.check_fully_typed(M; own = true)
println("the check: ", round(t; digits = 1), " s")
inlib(m::Module) = m === lib || (parentmodule(m) !== m && inlib(parentmodule(m)))
# a closure type of the library whose parameters hold a type value
function typevalued_closure(@nospecialize(T))
    T isa DataType || return false
    startswith(String(T.name.name), "#") || return false
    inlib(T.name.module) || return false
    return any(p -> p isa DataType && p.name === Type.body.name, T.parameters)
end
seen = Dict{String, Set{Any}}()
function note!(@nospecialize(T))
    typevalued_closure(T) || return
    push!(get!(Set{Any}, seen, String(T.name.name)), T)
end
function scan(@nospecialize(t), depth = 0)
    depth > 3 && return
    t isa DataType || return
    note!(t)
    for p in t.parameters
        scan(p, depth + 1)
    end
end
where_defined = Dict{Core.TypeName, String}()
Base.visit(Core.methodtable) do m
    s = Base.unwrap_unionall(m.sig)
    if s isa DataType && !isempty(s.parameters)
        c = Base.unwrap_unionall(s.parameters[1])
        c isa DataType && startswith(String(c.name.name), "#") && inlib(c.name.module) &&
            (where_defined[c.name] = string(m.file, ":", m.line))
    end
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance || continue
        scan(Base.unwrap_unionall(mi.specTypes))
    end
end
rows = sort!([(length(v), k, first(v)) for (k, v) in seen]; rev = true, by = first)
println("closure types of the library with a captured type value: ", length(rows), "; their distinct instances: ",
        sum(first, rows; init = 0))
for (n, k, T) in rows
    println(lpad(n, 6), "  ", k, "  ", get(where_defined, T.name, "?"))
end
