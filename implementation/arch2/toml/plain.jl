# E-945: the plain layer (rule 20's `OldPkg`): `TOML.print` as it is, for any dictionaries. It turns the tree into the trait layer's
# tables, once, with the user's function where a value is none of TOML's.
module TOMLPrinter
using TraitWorld: Dynamic
import ..TraitTOML as TT
const Val = Dynamic{TT.Value}
const BaseTOMLValue = Union{AbstractVector, AbstractDict, Bool, Integer, AbstractFloat, AbstractString, Base.TOML.DateTime, Base.TOML.Time, Base.TOML.Date}

function to_toml_value(@nospecialize(f::Function), value)
    f === identity && error("type `$(typeof(value))` is not a valid TOML type, pass a conversion function to `TOML.print`")
    toml_value = f(value)
    toml_value isa BaseTOMLValue || error("TOML syntax function for type `$(typeof(value))` did not return a valid TOML type but a `$(typeof(toml_value))`")
    return toml_value
end
struct Tree; f::Function; from::Base.IdSet; to::IdSet{Any}; end          # the user's function; the inline tables, before and after
value(t::Tree, @nospecialize(v)) = v isa AbstractDict ? Val(table(t, v)) : v isa AbstractVector ? Val(TT.List(list(t, v))) :
    v isa AbstractFloat ? Val(Float64(v)) : v isa BaseTOMLValue ? Val(v) : value(t, to_toml_value(t.f, v))
# (an array is one of tables by its own elements, not by what the user's function makes of them)
list(t::Tree, v) = (vs = Val[value(t, x) for x in v]; all(x -> x isa AbstractDict, v) ? vs : Val[Val(TT.Inline(x)) for x in vs])
function table(t::Tree, d::AbstractDict)
    names = String[String(k) for k in keys(d)]
    r = TT.Table(names, Dict{String, Val}(String(k) => value(t, v) for (k, v) in d))
    d in t.from && push!(t.to, r)
    return r
end
function print(f::Function, io::IO, a::AbstractDict; sorted::Bool = false, by = identity, inline_tables::IdSet{<:AbstractDict} = IdSet{Dict{String}}())
    t = Tree(f, inline_tables, IdSet{Any}())
    TT.print_toml(io, table(t, a); sorted, less = (a, b) -> isless(by(a), by(b)), inline = t.to)
end
print(f::Function, a::AbstractDict; kws...) = print(f, stdout, a; kws...)
print(io::IO, a::AbstractDict; kws...) = print(identity, io, a; kws...)
print(a::AbstractDict; kws...) = print(identity, stdout, a; kws...)
end
