include("lib.jl")
mod("P0", "export Q\nstruct Q; a::Int; end"); Core.eval(Main, :(using Main.P0))
for (i, (r, b)) in enumerate([("Bool", "isless([Q(a)], [Q(2)])"), ("Bool", "[Q(a)] < [Q(2)]"), ("Int", "cmp([Q(a)], [Q(2)])"), ("Int", "cmp((Q(a), 1), (Q(2), 1))"), ("Vector{Q}", "sort([Q(a), Q(2)])"), ("Q", "maximum([Q(a), Q(2)])"), ("Int", "searchsortedfirst([Q(a)], Q(2))"), ("Q", "sum([Q(a), Q(2)])"), ("Q", "reduce(+, [Q(a), Q(2)])"), ("String", "join(sort([Q(a), Q(2)]))"), ("Vector{Vector{Q}}", "sort([[Q(a)], [Q(2)]])"), ("Int", "length(sort!([Q(a), Q(2)]))"), ("Q", "clamp(Q(a), Q(1), Q(2))"), ("Q", "a > 5 ? clamp(Q(a), Q(1), Q(2)) : Q(1)"), ("Int", "count(>(Q(a)), [Q(2)])"), ("Vector{Q}", "cumsum([Q(a), Q(2)])"), ("Q", "[Q(a), Q(2)][Q(1)]")])
    mod("V$i", "using ..P0\nexport h\nfunction h(a::Int)::$r\n    return $b\nend"; n = 260); println("      $b"); run("V$i.h(1)"; n = 120)
end
