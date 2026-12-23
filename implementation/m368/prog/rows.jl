# m368 (E-825): the rows. m: the methods in order, F the function; warm: calls before the event; ev: the event (a method
# added, a membership added or ended), F in it the function; fin: calls after it with the method's value, :A an
# ambiguity's MethodError. `call`: how a caller passes its arguments.
const U4 = "F(x::Union{Gro,Int}) = 4"; const G2 = "F(@nospecialize(x::Gro)) = 2"; const A3 = "F(@nospecialize(x)) = 3"
row(m, warm, fin; ev = "", call = "") = (; m, warm, ev, fin, call)
const S1 = ["(\"s\",)"]
const F1 = ["(1,)" => 4, "(GW(1),)" => 2, "('c',)" => 3]
const ROWS = [
    "union"      => row([U4, G2, A3], S1, F1),
    "union-r"    => row([A3, G2, U4], S1, F1),
    "bound"      => row(["F(x::T) where {T<:Union{Gro,Int}} = 4", G2, A3], S1, F1),
    "nested"     => row(["F(x::Union{Vector{<:Gro},Vector{Int}}) = 4", "F(@nospecialize(x::Vector{<:Gro})) = 2", A3], S1,
                        ["([1],)" => 4, "([GW(1)],)" => 2, "(['c'],)" => 3]),
    "vararg"     => row(["F(x::Union{Gro,Int}...) = 4", G2, "F(@nospecialize(x...)) = 3"], S1, F1),
    "vararg2"    => row(["F(x::Union{Gro,Int}...) = 4", "F(@nospecialize(x::Gro...)) = 2", "F(@nospecialize(x...)) = 3"], ["(\"s\", 'c')", "(\"s\",)"],
                        ["(1, 1)" => 4, "(GW(1), 1)" => 4, "(GW(1), GW(1))" => 2, "(1, 'c')" => 3]),
    "keyword"    => row(["F(x::Union{Gro,Int}; k = 0) = 4", "F(@nospecialize(x::Gro); k = 0) = 2", "F(@nospecialize(x); k = 0) = 3"], S1, F1; call = "; k = 1"),
    "type"       => row(["F(x::Union{Type{<:Gro},Type{Int}}) = 4", "F(@nospecialize(x::Type{<:Gro})) = 2", A3], S1,
                        ["(Int,)" => 4, "(GW{Int},)" => 2, "(String,)" => 3]),
    "param"      => row(["F(x::Union{Vector{S},Gro}) where {S} = 4", "F(@nospecialize(x::Gro)) = 2", A3], S1,
                        ["(UInt8[1],)" => 4, "(GW(1),)" => 2, "('c',)" => 3]),
    "diagonal"   => row(["F(x::T, y::T) where {T<:Union{Gro,Int}} = 4", "F(@nospecialize(x::Gro), @nospecialize(y::Gro)) = 2", "F(@nospecialize(x), @nospecialize(y)) = 3"], ["(\"s\", 'c')"],
                        ["(1, 1)" => 4, "(1, 'c')" => 3, "(BV(), GW(1))" => 2]),
    "two"        => row(["F(x::Nam) = 4", G2, A3], S1, ["(NV(),)" => 4, "(GW(1),)" => 2, "(BV(),)" => :A]),
    "two-r"      => row([G2, "F(x::Nam) = 4", A3], S1, ["(NV(),)" => 4, "(GW(1),)" => 2, "(BV(),)" => :A]),
    "two-union"  => row(["F(x::Union{Nam,Int}) = 4", G2, A3], S1, ["(1,)" => 4, "(NV(),)" => 4, "(GW(1),)" => 2]),
    "subset"     => row(["F(x::Gro) = 4", "F(@nospecialize(x::Sbs)) = 2", A3], S1, ["(GW(1),)" => 4, "(SV(),)" => 2, "(1,)" => 3]),
    "second"     => row(["F(@nospecialize(x::Nam), @nospecialize(y)) = 3", "F(x::Gro, y) = 2"], ["(NV(), \"s\")"],
                        ["(NV(), 1)" => 3, "(GW(1), 1)" => 2, "(BV(), 1)" => :A]),
    "abstract"   => row(["F(@nospecialize(x::AV), @nospecialize(y)) = 3", "F(x::Union{Gro,Int}, y::Int) = 4", "F(@nospecialize(x::Gro), y::Union{Int,String}) = 2"], ["(AN(), 'c')"],
                        ["(AN(), 1)" => 3, "(AM(), 1)" => :A, "(AM(), \"s\")" => :A, "(AM(), 'c')" => 3]),
    "tuple"      => row(["F(@nospecialize(x::Tuple)) = 3", "F(x::Union{Tuple{Gro},Tuple{Int}}) = 4", "F(@nospecialize(x::Tuple{Gro})) = 2"], ["((\"s\",),)"],
                        ["((1,),)" => 4, "((GW(1),),)" => 2, "(('c',),)" => 3]),
    "tuple-2"    => row(["F(@nospecialize(x::Tuple), @nospecialize(y)) = 3", "F(x::Union{Tuple{Gro},Tuple{Int}}, y::Int) = 4"], ["((\"s\",), \"s\")"],
                        ["((1,), 1)" => 4, "((GW(1),), 1)" => 4, "(('c',), 1)" => 3]),
    # a method added, a membership added or ended, after the entry is made
    "add-union"  => row([G2, A3], [S1; "(GW(1),)"], F1; ev = "$U4"),
    "add-member" => row([G2, A3], S1, ["(EM(),)" => 5, "(GW(1),)" => 2, "('c',)" => 3]; ev = "F(x::EM) = 5"),
    "join"       => row([U4, G2, A3], S1, ["(LT(),)" => 2, "(1,)" => 4, "('c',)" => 3]; ev = "@implement Gro LT"),
    "join-second"=> row(["F(@nospecialize(x::Nam), @nospecialize(y)) = 3", "F(x::Gro, y) = 2"], ["(NV(), \"s\")"],
                        ["(NV(), 1)" => :A, "(NV(), \"s\")" => :A, "(GW(1), 1)" => 2]; ev = "@implement Gro NV"),
    "join-equal" => row([U4, G2, A3], S1, ["(1,)" => 2, "(GW(1),)" => 2, "('c',)" => 3]; ev = "@implement Gro Int"),
    "join-equal-r"=> row([G2, U4, A3], S1, ["(1,)" => 4, "(GW(1),)" => 4, "('c',)" => 3]; ev = "@implement Gro Int"),
    "end"        => row([G2, A3], S1, ["(EM(),)" => 3, "(GW(1),)" => 2]; ev = "delete_membership(Gro, EM)"),
    # (one method covered by another only through the membership that ends)
    "end-cover"  => row(["F(x::Union{Int,String}, y::Union{Gro,EM}) = 4", "F(x::Int, @nospecialize(y::Gro)) = 2", "F(x, @nospecialize(y)) = 3"], ["(1, \"s\")"],
                        ["(1, EM())" => 4, "(1, GW(1))" => 2, "(1, 'c')" => 3]; ev = "delete_membership(Gro, EM)"),
    # an order that runs in a circle: `Number` before `Sbs`, `Sbs` before `Union{Gro,Int}`, `Union{Gro,Int}` before `Number`
    "circle"     => row(["F(@nospecialize(x::Number)) = 5", "F(@nospecialize(x::Union{Gro,Int})) = 4", "F(@nospecialize(x::Sbs)) = 2"], ["(1.0,)"],
                        ["(1,)" => 4, "(1.0,)" => 5, "(GW(1),)" => 4, "(SV(),)" => 2]),
    "circle-join"=> row(["F(@nospecialize(x::Number)) = 5", "F(@nospecialize(x::Union{Gro,Int})) = 4", "F(@nospecialize(x::Sbs)) = 2"], ["(1.0,)"],
                        ["(1,)" => 4, "(1.0,)" => 5, "(GW(1),)" => 4, "(SV(),)" => 2]; ev = "@implement Sbs Bool"),
    # two signatures equal through a membership (finding 475: the later method replaces the earlier, or is the more specific)
    "end-union"  => row(["F(x::Union{Gro,EM}) = 4", G2, A3], S1, ["(EM(),)" => 4, "(GW(1),)" => 2, "('c',)" => 3]; ev = "delete_membership(Gro, EM)"),
    "end-union-r"=> row([G2, "F(x::Union{Gro,EM}) = 4", A3], S1, ["(EM(),)" => 4, "(GW(1),)" => 2, "('c',)" => 3]; ev = "delete_membership(Gro, EM)"),
    # a method added while the membership that puts it under a guard holds
    "end-added"  => row([G2, A3], S1, ["(EM(),)" => 5, "(GW(1),)" => 2, "('c',)" => 3]; ev = "F(x::EM) = 5; delete_membership(Gro, EM)"),
    "end-subset" => row(["F(x::Gro) = 4", "F(@nospecialize(x::Sbs)) = 2", A3], S1, ["(SV(),)" => 2, "(GW(1),)" => 4, "(1,)" => 3]; ev = "delete_membership(Gro, Sbs)"),
]
const FW = [string(p, v) for v in ("a", "b") for p in ("dyn", "stat", "top")]   # `b`: the final calls are made before the event too
nargs(r) = length(Meta.parse(first(r.fin)[1]).args)
function defs(r, F)
    n = nargs(r); xs = join(["x$i" for i in 1:n], ", "); rs = join(["r[$i]" for i in 1:n], ", ")
    [[replace(m, r"\bF\b" => F) for m in r.m]; "$(F)_D(r::Vector{Any}) = $F($rs$(r.call))"; "$(F)_S($xs) = $F($xs$(r.call))"]
end
