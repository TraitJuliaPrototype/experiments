# the instances the session compiled so far (--trace-compile), by whose code each is and at whose types. Included in the session: its types are known.
let rows = String[], own = Set([:TraitTables, :TraitCSV, :TraitMakie]), jl(m) = m === Base || m === Core || (p = pathof(m); p !== nothing && startswith(p, Sys.STDLIB))
    root(m) = Base.moduleroot(m)
    function mods!(s, @nospecialize(t), d = 0)
        d > 12 && return s
        t isa Union && return mods!(mods!(s, t.a, d + 1), t.b, d + 1)
        t isa UnionAll && return mods!(mods!(s, t.var.ub, d + 1), t.body, d + 1)
        t isa Core.TypeofVararg && return isdefined(t, :T) ? mods!(s, t.T, d + 1) : s
        t isa TypeVar && return mods!(s, t.ub, d + 1)
        t isa DataType || return s
        push!(s, root(t.name.module)); foreach(p -> mods!(s, p, d + 1), t.parameters)
        return s
    end
    # a module that names every loaded package, as the trace does
    N = Module(:Names); for x in Base.loaded_modules_array(); x === Main || Core.eval(N, :(const $(nameof(x)) = $x)); end; Core.eval(N, :(const Main = $Main))
    # a type the session made: `Main`'s, or a table at a schema (`Table{S}`, `S` no `Any`)
    made(@nospecialize(t), d = 0) = d > 12 ? false : t isa Union ? made(t.a, d + 1) || made(t.b, d + 1) : t isa UnionAll ? made(t.body, d + 1) : t isa Core.TypeofVararg ? isdefined(t, :T) && made(t.T, d + 1) :
        t isa DataType && (root(t.name.module) === Main || t.name.name === :Table && !(t.parameters[1] === Any || t.parameters[1] isa TypeVar) || any(p -> made(p, d + 1), t.parameters))
    Libc.flush_cstdio()
    for l in readlines(ENV["TRACEFILE"])
        startswith(l, "precompile(") || continue
        again = occursin("# recompile", l); src = l[12:something(findlast(')', first(split(l, " # recompile"))), lastindex(l)) - 1]
        class, who, name = "unread", "", ""
        try
            sig = Core.eval(N, Meta.parse(src))
            m = which(sig); r = root(m.module); name = string(m.name); who = string(nameof(r))
            s = mods!(Set{Module}(), sig); user = made(sig); theirs = any(x -> nameof(x) in own, s)
            class = nameof(r) in own ? (user ? "own, the session's types" : "own") : jl(r) ? (user ? "Julia's, the session's types" : theirs ? "Julia's, their types" : "Julia's") :
                    r === Main ? "the user's" : nameof(r) === :TraitWorld ? (theirs ? "TraitWorld, their types" : "TraitWorld") : "other package"
        catch
            m = match(r"\b(TraitTables|TraitCSV|TraitMakie)\b", src); m === nothing || (class = "unread, names their package")
        end
        push!(rows, join((class, who, name, again ? "again" : "first", src), '\t'))
    end
    write(ENV["OUTTSV"], join(rows, '\n'), '\n')
end
