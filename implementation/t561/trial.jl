# t561: a trial, made in the session: `hasintersect` answers "no" only where no membership could change it. A program follows, run with it.
#     trial.jl <program> [arg ...]
let C = Base.Compiler
    @eval Base function hasintersect(@nospecialize(a), @nospecialize(b))
        typeintersect(a, b) !== Bottom && return true
        return $C.negative_fold_blocked(a, b)
    end
    # (two places ask by `<:` whether a field's name could be an `Int` or a `Symbol`: the same question)
    s = read(joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "tfuncs.jl"), String); q = "!(Int <: name || Symbol <: name)"
    for h in ("@nospecs function _getfield_tfunc(𝕃::JLTypeLattice", "@nospecs function _fieldtype_tfunc(")
        get(ENV, "NAMES", "") == "" && break
        r = findfirst(h, s); r === nothing && continue
        f = Meta.parse(s, first(r))[1]; t = s[first(r):Meta.parse(s, first(r))[2]-1]
        Core.eval(C, Meta.parse(replace(t, q => "!(hasintersect(Int, name) || hasintersect(Symbol, name))")))
    end
    Base.invokelatest(C.activate_codegen!)
end
p = popfirst!(ARGS); include(joinpath(@__DIR__, p))
