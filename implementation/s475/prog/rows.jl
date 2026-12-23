# s475 (E-888): the rows: each condition of the rule (README §1) where it holds and where it fails. The format is m368's
# (`../../m368/prog/rows.jl`): m the methods in order, F the function; warm: calls before the event; ev: the event (a method
# added, a membership added or ended); fin: calls after it with the method's value, :A an ambiguity's MethodError. `at`: the
# types a third caller is compiled at (Ref{T}), where compiled code chooses among several methods.
row(m, warm, fin; ev = "", at = "", call = "") = (; m, warm, ev, fin, at, call)
const G = "F(x::Gro) = 2"; const N = "F(x::Nam) = 3"
const ROWS = [
    # rule 1: a closed type before a set; `Any` after it
    "1-closed"     => row(["F(x::AV) = 1", G], ["(AN(),)"], ["(AM(),)" => 1, "(AN(),)" => 1, "(GW(1),)" => 2]; at = "(AV,)"),
    "1-any"        => row(["F(x) = 1", G], ["(1,)"], ["(1,)" => 1, "(AM(),)" => 2]; at = "(Any,)"),
    "1-param"      => row(["F(x::Vector{AM}) = 1", "F(x::Vector{<:Gro}) = 2", "F(x::Vector{<:AV}) = 3"], ["([1],)"], ["(AM[],)" => 1, "(BV[],)" => 2, "(AN[],)" => 3, "(AV[],)" => 3]; at = "(Vector,)"),
    # rule 2: a subset before its superset; two sets are not ordered
    "2-subset"     => row([G, "F(x::Sbs) = 1"], ["(GW(1),)"], ["(SV(),)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "2-unrelated"  => row([G, N], ["(GW(1),)"], ["(BV(),)" => :A, "(GW(1),)" => 2, "(NV(),)" => 3]; at = "(Gro,)"),
    # rule 3: a union against a set: every part before it, one part not, the same set in it
    "3-all"        => row(["F(x::Union{Sbs,EM}) = 1", G], ["(GW(1),)"], ["(SV(),)" => 1, "(EM(),)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "3-one"        => row(["F(x::Union{Nam,EM}) = 1", G], ["(GW(1),)"], ["(EM(),)" => :A, "(BV(),)" => :A, "(NV(),)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "3-one-r"      => row([G, "F(x::Union{Nam,EM}) = 1"], ["(GW(1),)"], ["(EM(),)" => :A, "(BV(),)" => :A, "(NV(),)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "3-bound"      => row(["F(x::T) where {T<:Union{Nam,Int}} = 1", G], ["(GW(1),)"], ["(1,)" => 1, "(BV(),)" => :A, "(GW(1),)" => 2]; at = "(Gro,)"),
    "3-inside"     => row(["F(x::Vector{<:Union{Nam,Int}}) = 1", "F(x::Vector{<:Gro}) = 2"], ["([GW(1)],)"], ["([1],)" => 1, "([BV()],)" => :A, "([GW(1)],)" => 2]; at = "(Vector{<:Gro},)"),
    "3-second"     => row(["F(x, y::Union{Nam,Int}) = 1", "F(x, y::Gro) = 2"], ["(1, GW(1))"], ["(1, 1)" => 1, "(1, BV())" => :A, "(1, GW(1))" => 2]; at = "(Any,Gro)"),
    # rule 3: a union with a set against a closed type
    "3-closed"     => row(["F(x::Union{Gro,Int}) = 2", "F(x::Number) = 1"], ["(1.0,)"], ["(1,)" => 1, "(1.0,)" => 1, "(GW(1),)" => 2]; at = "(Number,)"),
    "3-closed-in"  => row(["F(x::Union{Gro,Number}) = 2", "F(x::Int) = 1"], ["(1.0,)"], ["(1,)" => 1, "(1.0,)" => 2, "(GW(1),)" => 2]; at = "(Number,)"),
    "3-circle"     => row(["F(x::Number) = 1", "F(x::Union{Gro,Int}) = 4", G], ["(1.0,)"], ["(1,)" => 1, "(1.0,)" => 1, "(GW(1),)" => 2]; at = "(Number,)", ev = "@implement Gro Int"),
    # rule 4: an intersection before its parts, and in a union
    "4-all"        => row([G, N, "F(x::Core.All{Gro,Nam}) = 1"], ["(GW(1),)"], ["(BV(),)" => 1, "(GW(1),)" => 2, "(NV(),)" => 3]; at = "(Gro,)"),
    "4-in-union"   => row([G, N, "F(x::Union{Core.All{Gro,Nam},Int}) = 1"], ["(GW(1),)"], ["(BV(),)" => 1, "(1,)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "4-closed"     => row([N, "F(x::Core.All{AV,Gro}) = 1", "F(x::AV) = 4"], ["(AN(),)"], ["(AM(),)" => 1, "(AN(),)" => 4]; at = "(AV,)"),
    # rule 5: the narrower as written
    "5-union"      => row(["F(x::Union{Gro,Int}) = 1", G], ["(1,)"], ["(1,)" => 1, "(GW(1),)" => 2]; at = "(Gro,)"),
    "5-neither"    => row(["F(x::Union{Gro,Int}) = 1", "F(x::Union{Gro,String}) = 2"], ["(1,)"], ["(1,)" => 1, "(\"s\",)" => 2, "(GW(1),)" => :A]; at = "(Gro,)"),
    # the same method (475)
    "same-member"  => row(["F(x::Union{Gro,EM}) = 1", G], ["(GW(1),)"], ["(EM(),)" => 2, "(GW(1),)" => 2]; at = "(Gro,)"),
    "same-member-r"=> row([G, "F(x::Union{Gro,EM}) = 1"], ["(GW(1),)"], ["(EM(),)" => 2, "(GW(1),)" => 2]; at = "(Gro,)"),
    "same-end"     => row(["F(x::Union{Gro,EM}) = 1", G], ["(GW(1),)", "(EM(),)"], ["(EM(),)" => 1, "(GW(1),)" => 2]; ev = "delete_membership(Gro, EM)", at = "(Gro,)"),
    "same-end-r"   => row([G, "F(x::Union{Gro,EM}) = 1"], ["(GW(1),)", "(EM(),)"], ["(EM(),)" => 1, "(GW(1),)" => 2]; ev = "delete_membership(Gro, EM)", at = "(Gro,)"),
    "same-join"    => row([G, "F(x::Union{Gro,LT}) = 1"], ["(GW(1),)", "(LT(),)"], ["(LT(),)" => 2, "(GW(1),)" => 2]; ev = "@implement Gro LT", at = "(Gro,)"),
    "same-written" => row([G, "F(y::Gro) = 1"], ["(GW(1),)"], ["(GW(1),)" => 1]; at = "(Gro,)"),
    "same-subset"  => row(["F(x::Union{Gro,Sbs}) = 1", G], ["(GW(1),)"], ["(SV(),)" => 2, "(GW(1),)" => 2]; at = "(Gro,)"),
    "same-subset-r"=> row([G, "F(x::Union{Gro,Sbs}) = 1"], ["(GW(1),)"], ["(SV(),)" => 2, "(GW(1),)" => 2]; at = "(Gro,)"),
    # a type's membership ends or begins: no order changes (476); a set's does
    "end-order"    => row(["F(x::Union{Gro,EM}) = 1", "F(x::Union{Gro,Int}) = 2"], ["(GW(1),)", "(1,)"], ["(GW(1),)" => :A, "(1,)" => 2, "(EM(),)" => 1]; ev = "delete_membership(Gro, EM)", at = "(Gro,)"),
    "before-end"   => row(["F(x::Union{Gro,EM}) = 1", "F(x::Union{Gro,Int}) = 2"], ["(1,)"], ["(GW(1),)" => :A, "(1,)" => 2, "(EM(),)" => :A]; at = "(Gro,)"),
    "join-order"   => row(["F(x::Union{Gro,LT}) = 1", "F(x::Union{Gro,Int}) = 2"], ["(GW(1),)", "(1,)"], ["(GW(1),)" => :A, "(1,)" => 2, "(LT(),)" => :A]; ev = "@implement Gro LT", at = "(Gro,)"),
    "end-subset"   => row([G, "F(x::Sbs) = 1"], ["(SV(),)"], ["(SV(),)" => 1, "(GW(1),)" => 2]; ev = "delete_membership(Gro, Sbs)", at = "(Gro,)"),
    "join-subset"  => row([G, N], ["(BV(),)"], ["(BV(),)" => 3, "(NV(),)" => 3, "(GW(1),)" => 2]; ev = "@implement Gro Nam", at = "(Gro,)"),
    # an insertion that makes a call ambiguous (477), and one that does not
    "insert-ambig" => row([N, "F(x::Union{Nam,Int}) = 1"], ["(BV(),)", "(NV(),)"], ["(BV(),)" => :A, "(NV(),)" => 3, "(GW(1),)" => 2]; ev = G, at = "(Nam,)"),
    "insert-under" => row([N, "F(x::Union{Nam,Int}) = 1"], ["(BV(),)", "(NV(),)"], ["(BV(),)" => 3, "(NV(),)" => 3, "(1,)" => 1]; ev = "F(x::Union{Nam,Int,String}) = 2", at = "(Nam,)"),
    # compiled code against dispatch (496): a chain through a method that applies too
    "chain"        => row([N, G, "F(x::Union{Int,Gro}) = 4"], ["(GW(1),)"], ["(BV(),)" => :A, "(GW(1),)" => 2, "(1,)" => 4]; at = "(Gro,)"),
    "chain-none"   => row([N, G], ["(GW(1),)"], ["(BV(),)" => :A, "(GW(1),)" => 2]; at = "(Gro,)"),
]
const FW = [string(p, v) for v in ("a", "b") for p in ("dyn", "stat", "wide", "top")]   # `b`: the final calls are made before the event too
nargs(r) = length(Meta.parse(first(r.fin)[1]).args)
function defs(r, F)
    n = nargs(r); xs = join(["x$i" for i in 1:n], ", "); rs = join(["r[$i]" for i in 1:n], ", ")
    ts = [string(t) for t in Meta.parse(r.at).args]
    [[replace(m, r"\bF\b" => F) for m in r.m]; "$(F)_D(r::Vector{Any}) = $F($rs)"; "$(F)_S($xs) = $F($xs)"
     "$(F)_W(" * join(["r$i::Ref{$t}" for (i, t) in enumerate(ts)], ", ") * ") = $F(" * join(["r$i[]" for i in 1:n], ", ") * ")"
     "$(F)_R($xs) = (" * join(["Ref{$t}(x$i)," for (i, t) in enumerate(ts)], " ") * ")"
     "$(F)_I($xs) = " * join(["x$i isa $t" for (i, t) in enumerate(ts)], " && ")]
end
