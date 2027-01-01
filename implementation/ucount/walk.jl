# E-1028: which instances have a named type variable that is no single type?
#   julia -L walk.jl main.jl <workload> <outdir>
# The workload file is `USING` lines, a line `#--- work`, then the work. The method table is walked after the `using`
# lines and again after the work; an instance that is new in the second walk was made by the work.
module Walk
const CC = Base.Compiler
"Where a binding falls, or `nothing` where it is no type (a number, a symbol, `Union{}`, unbound)."
function class(@nospecialize b)
    (b isa Type && b !== Union{}) || return nothing
    b === Any && return "Any"
    if b isa Union
        us = Base.uniontypes(b)
        return length(us) == 2 && (Missing in us || Nothing in us) ? "option" : "union"
    end
    u = Base.unwrap_unionall(b)
    u isa DataType && u.name === Type.body.name && return "single"
    b isa UnionAll && return "unionall"
    return isconcretetype(b) ? "single" : "abstract"
end
rootname(m::Module) = string(nameof(Base.moduleroot(m)))
function vars(@nospecialize s)
    vs = TypeVar[]
    while s isa UnionAll; push!(vs, s.var); s = s.body; end
    return vs, s
end
"How often `v` stands in `T`, and how often outside every `Type{…}`."
function occurs(@nospecialize(T), v::TypeVar, intype::Bool = false)
    T === v && return (1, intype ? 0 : 1)
    if T isa DataType
        t = intype || T.name === Type.body.name
        a = 0; b = 0
        for p in T.parameters; x, y = occurs(p, v, t); a += x; b += y; end
        return (a, b)
    elseif T isa Union
        x = occurs(T.a, v, intype); y = occurs(T.b, v, intype); return (x[1] + y[1], x[2] + y[2])
    elseif T isa UnionAll
        x = occurs(T.var.ub, v, intype); y = occurs(T.body, v, intype); return (x[1] + y[1], x[2] + y[2])
    elseif T isa TypeVar
        return occurs(T.ub, v, intype)
    elseif T isa Core.TypeofVararg
        x = isdefined(T, :T) ? occurs(T.T, v, intype) : (0, 0)
        y = isdefined(T, :N) ? occurs(T.N, v, intype) : (0, 0)
        return (x[1] + y[1], x[2] + y[2])
    end
    return (0, 0)
end
clean(x) = replace(string(x), r"[\t\n]+" => " ")
function walk()
    seen = IdDict{Core.MethodInstance,Any}()
    Base.visit(Core.methodtable) do m
        m isa Method || return true
        rootname(m.module) in ("Main", "Walk") && return true
        vs, body = vars(m.sig)
        any(v -> !startswith(string(v.name), '#'), vs) || return true
        for mi in Base.specializations(m)
            Base.isdispatchtuple(mi.specTypes) || continue
            c = isdefined(mi, :cache) ? mi.cache : nothing
            inferred = false
            while c isa Core.CodeInstance
                inferred |= c.owner === nothing
                c = isdefined(c, :next) ? c.next : nothing
            end
            inferred && (seen[mi] = m)
        end
        true
    end
    return seen
end
function write_(out, before, after)
    open(out, "w") do io
        for (mi, m) in after
            vs, body = vars(m.sig)
            ps = body.parameters
            binds = String[]
            for (i, (v, b)) in enumerate(zip(vs, mi.sparam_vals))
                startswith(string(v.name), '#') && continue
                k = class(b); k === nothing && continue
                n = 0; nt = 0
                for p in ps; x, y = occurs(p, v); n += x; nt += y; end
                for w in vs; w === v && continue; x, y = occurs(w.ub, v); n += x; nt += y; end
                push!(binds, join((v.name, k, n, nt, first(clean(b), 120)), "\x1f"))
            end
            isempty(binds) && continue
            new = haskey(before, mi) ? "load" : "work"
            println(io, join((new, rootname(m.module), clean(m.module), clean(m.name), clean(m.file), m.line,
                              join(binds, "\x1e"), first(clean(mi.specTypes), 240)), '\t'))
        end
    end
end
end
