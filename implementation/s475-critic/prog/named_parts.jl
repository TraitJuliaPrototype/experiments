# The condition of the named-part report (the review's addition, finding 550). Included by report.jl and report_all.jl.
# It asks the build's own order (`Base.morespecific`) and reads the table; nothing else.
#
# The closed twin of a signature: the signature with every arm that is a trait dropped from every union where a
# narrower type gives a narrower signature (an argument, a tuple's element, a variable's upper bound, a Vararg's type).
# No twin where no arm is dropped, or where an argument is left with no arm.
#
# A method m hides a named part of a method u where all four hold:
#   1. m meets u's closed twin C;
#   2. u does not come before m;
#   3. C comes before m (a method written at C would take those calls);
#   4. no third method that takes all of what C and m share comes before m.
using TraitWorld
isset(@nospecialize(t)) = (u = Base.unwrap_unionall(t); u isa DataType && ccall(:jl_is_open_set, Cint, (Any,), u) != 0)
const TUPLENAME = Tuple.name

# the twin of a type at a place where narrowing the type narrows the signature; `nothing` where no arm is left
function twin(@nospecialize(t))
    if t isa Union
        a = isset(t.a) ? nothing : twin(t.a); b = isset(t.b) ? nothing : twin(t.b)
        return a === nothing ? b : b === nothing ? a : Union{a, b}
    elseif t isa UnionAll
        ub = twin(t.var.ub); ub === nothing && return nothing
        body = twin(t.body); body === nothing && return nothing
        ub === t.var.ub && body === t.body && return t
        v = TypeVar(t.var.name, t.var.lb, ub)
        return UnionAll(v, body === t.body ? t{v} : UnionAll(t.var, body){v})
    elseif t isa Core.TypeofVararg
        isdefined(t, :T) || return t
        e = twin(t.T); e === nothing && return nothing
        return e === t.T ? t : (isdefined(t, :N) ? Vararg{e, t.N} : Vararg{e})
    elseif t isa DataType && t.name === TUPLENAME
        ps = Any[twin(p) for p in t.parameters]
        any(isnothing, ps) && return nothing
        return all(i -> ps[i] === t.parameters[i], eachindex(ps)) ? t : Tuple{ps...}
    end
    return t            # a variable, a closed type, a trait alone, a parameter of another type: as written
end
closed_twin(m::Method) = (c = twin(m.sig); c === nothing || c == m.sig ? nothing : c)

before(@nospecialize(a), @nospecialize(b)) = Base.morespecific(a, b)
hidden_parts(f) = hidden_parts(collect(methods(f)))
function hidden_parts(ms::Vector{Method})
    out = String[]
    for u in ms
        C = closed_twin(u); C === nothing && continue
        for m in ms
            m === u && continue
            at = typeintersect(C, m.sig); at === Union{} && continue                        # 1
            before(u.sig, m.sig) && continue                                                 # 2
            before(C, m.sig) || continue                                                     # 3
            any(t -> t !== u && t !== m && at <: t.sig && before(t.sig, m.sig), ms) && continue   # 4
            sg(x) = join(Base.unwrap_unionall(x).parameters[2:end], ", ")
            push!(out, "($(sg(m.sig))) hides ($(sg(C))) of ($(sg(u.sig)))" * (before(m.sig, u.sig) ? "" : "  [the two are not ordered]"))
        end
    end
    out
end
