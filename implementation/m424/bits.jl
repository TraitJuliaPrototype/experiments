# m424 (E-795): the two bits a type keeps about its bounds (`applies_open_bounds`, `applies_param_bounds`), against the
# definition computed here from the declarations, for every type that is reachable; and types made before their declaration
# has its supertype.      bits.jl
using TraitWorld
bit(t, g) = ccall(:jl_applies_bounds, Cint, (Any, Cint), t, g) != 0
names_set(t) = isa(t, Union{Type,TypeVar}) && ccall(:jl_has_open_set, Cint, (Any,), t) != 0
free(t) = Base.has_free_typevars(t)
decl(t) = Base.unwrap_unionall(t.name.wrapper)::DataType
# (since stage m440: an application asks what its fields ask, those that name a parameter)
fields(d) = d.name === Tuple.name || !isdefined(d, :types) ? Any[] : Any[f for f in d.types if free(f)]
const ALL = Base.IdSet{DataType}(); const NAMES = Base.IdSet{Core.TypeName}()
function visit(@nospecialize(t))
    todo = Any[t]
    while !isempty(todo)
        t = pop!(todo)
        if t isa UnionAll; push!(todo, t.var, t.body)
        elseif t isa TypeVar; push!(todo, t.lb, t.ub)
        elseif t isa Union; push!(todo, t.a, t.b)
        elseif t isa Core.TypeofVararg; isdefined(t, :T) && push!(todo, t.T)
        elseif t isa DataType && !(t in ALL)
            push!(ALL, t); append!(todo, t.parameters); push!(todo, t.name.wrapper); isdefined(t, :super) && push!(todo, t.super); t === decl(t) && append!(todo, fields(t))
            t.name in NAMES || for c in (t.name.cache, t.name.linearcache), i in 1:length(c); isassigned(c, i) && push!(todo, c[i]); end
            push!(NAMES, t.name)
        end
    end
end
function reach(M::Module, seen)
    M in seen && return; push!(seen, M)
    for n in names(M; all = true, imported = true)
        isdefined(M, n) || continue; Base.isdeprecated(M, n) && continue
        v = getglobal(M, n); v isa Module ? reach(v, seen) : v isa Type ? visit(v) : visit(typeof(v))
    end
end
# the definition, as the least fixed point
const BITS = (IdDict{DataType,Bool}(), IdDict{DataType,Bool}())
function def(@nospecialize(t), g)
    while t isa UnionAll
        lb, ub = t.var.lb, t.var.ub
        (g == 1 ? lb !== Union{} || free(ub) : names_set(lb) || names_set(ub)) && return true
        (def(lb, g) || def(ub, g)) && return true
        t = t.body
    end
    t isa Union && return def(t.a, g) || def(t.b, g)
    t isa Core.TypeofVararg && return isdefined(t, :T) && def(t.T, g)
    return t isa DataType && get(BITS[g+1], t, false)
end
function own(t::DataType, g)
    d = decl(t)
    d === t && (w = t.name.wrapper; (def(w, g) || (isdefined(t, :super) && def(t.super, g)) || any(f -> def(f, g), fields(t))) && return true)
    d === t || get(BITS[g+1], d, false) && return true
    d === t || (g == 0 && names_set(t) && get(BITS[2], d, false)) && return true
    return any(p -> def(p, g), t.parameters)
end
flush_print(x...) = (println(x...); flush(stdout))
function audit(what)
    empty!(ALL); empty!(NAMES); foreach(empty!, BITS); seen = Base.IdSet{Module}(); foreach(M -> reach(M, seen), [Main; Base.loaded_modules_array()]); flush(stdout)
    ch = true
    while ch
        ch = false
        for g in (1, 0), t in ALL; get(BITS[g+1], t, false) || own(t, g) && (BITS[g+1][t] = true; ch = true); end
    end
    low, high = Any[], Any[]   # (loops: a comprehension's closure would be compiled for each type)
    for g in 0:1, t in ALL
        d = get(BITS[g+1], t, false)
        d == bit(t, g) || push!(d ? low : high, Core.svec(t, g))
    end
    flush_print(rpad(what, 34), length(ALL), " types, open ", length(BITS[1]), ", param ", length(BITS[2]), "; missing ", length(low), ", too many ", length(high), isempty(low) ? "  right" : "  WRONG")
    for (t, g) in Iterators.take(vcat(low, high), 12); flush_print("    ", g, " ", first(string(t), 200)); end
end
audit("the library's image")
@trait Q
struct HT end; struct HU end; @implement Q HU
abstract type AQ{T<:Q} end; abstract type APlain{T,S} end; abstract type ABy{E,V<:AbstractVector{<:E}} end
struct Fi{T<:Q} end; struct Col{E,V<:AbstractVector{<:E}} end; struct Low{T,S>:T} end
# the declared type inside its own supertype, before that is known
struct W1{T} <: APlain{W1{T},T} end                       # plain
struct W2 <: APlain{W2,Vector{W2}} end                     # plain, no parameter
abstract type Two{T,S} <: AQ{T} end
struct W3{T} <: Two{T,Vector{W3{HU}}} end                  # asks by its supertype's supertype; `Vector{W3{HU}}` made before
abstract type TwoBy{E,V,S} <: ABy{E,V} end
struct W4{E,V} <: TwoBy{E,V,Vector{W4{Int,Vector{Int}}}} end
struct W5{V} <: APlain{Col{Q,V},Vector{W5{Vector{HU}}}} end    # a set given to a bound by parameter, in the supertype
struct W6{E,V} <: APlain{Col{E,V},E} end
struct W7{T<:Q} <: APlain{Vector{W7{T}},T} end
struct W8{T}; a::Vector{W8{T}}; b::Union{Nothing,W8{Vector{T}}}; end
struct W9{T,S>:T} <: APlain{T,Tuple{W9{T,S},S}} end
struct W11{T}; a::Vector{W11{T}}; b::Union{Nothing,Fi{T}}; end                       # a field asks; `Vector{W11{T}}` made before
struct W12{T}; n::W11{T}; m::Vector{W12{T}}; end                                        # its field's field
struct W13{E,V}; c::Vector{Col{E,V}}; d::Vector{W13{Int,Vector{Int}}}; end              # by parameter, in a field
struct W14{T}; a::Vector{W14{Int}}; b::T; c::Fi{HU}; end                                # a field without a parameter: nothing asks
primitive type W10{T} <: APlain{W10{T},Fi{T}} 8 end
const AL3{T} = Vector{W3{T}}; const AL4{E,V} = Vector{W4{E,V}}; const AL6{E,V} = Tuple{W6{E,V}}; const AL12{T} = Vector{W12{T}}
audit("types named in their supertype")
t(f) = try f(); :made catch e; e isa TypeError ? :raises : typeof(e) end
applications() = (t(() -> AL3{HT}), t(() -> W3{HT}), t(() -> AL4{Q,Vector{HT}}), t(() -> W5{Vector{HT}}), t(() -> AL6{Q,Vector{HT}}), t(() -> W7{HT}), t(() -> Low{HT,Q}), t(() -> W9{HT,Q}), t(() -> W10{HT}), t(() -> W11{HT}), t(() -> AL12{HT}), t(() -> W13{Q,Vector{HT}}))
row(p, want) = (a = Base.invokelatest(applications); println(rpad(p, 34), join(a, " "), all(==(want), a) ? "  right" : "  WRONG"))
row("none", :raises); @implement Q HT; row("member", :made)
audit("with a member"); delete_membership(Q, HT); row("ended", :raises); @implement Q HT; row("again", :made)
