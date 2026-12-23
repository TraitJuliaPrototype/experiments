# m510-review: a trial of a fix for finding 527, made in the session (the compiler's functions defined anew, then given to the runtime), then a program run.
#     trial527.jl <program>
# The rule: what a `typeassert` narrows away, one type of the value's union against one of the asserted type, is a negative like that of `isa`:
# the frame records the pair's absence, and where it has no final cell the type stays in the answer.
let C = Base.Compiler, s = read(joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "tfuncs.jl"), String)
    a = findfirst("function builtin_tfunction(interp::AbstractInterpreter", s)[1]; b = findnext("    return tf[3](𝕃ᵢ, argtypes...)\nend\n", s, a)
    f = s[a:prevind(s, first(b))] * "    f === typeassert && length(argtypes) == 2 && return typeassert_tfunc(𝕃ᵢ, argtypes[1], argtypes[2], sv)\n" * s[b]
    Core.eval(C, Meta.parse("""
    function typeassert_tfunc(𝕃::AbstractLattice, @nospecialize(v), @nospecialize(t), sv::Union{Nothing,AbsIntState})
        r = typeassert_tfunc(𝕃, v, t)
        T = instanceof_tfunc(t, true)[1]
        (T === Any || has_free_typevars(T) || !(names_open_set(widenconst(v)) || names_open_set(T))) && return r
        for a in uniontypes(widenconst(v)), b in uniontypes(T)
            if !hasintersect(a, b) && negative_fold_blocked(a, b, sv)
                r = tmerge(𝕃, r, a)
            end
        end
        return r
    end"""))
    Core.eval(C, Meta.parse(f)); Base.invokelatest(C.activate_codegen!)
end
p = popfirst!(ARGS); include(joinpath(@__DIR__, p))
