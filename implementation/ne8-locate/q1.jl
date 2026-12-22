# ne8-locate, question 1 (finding 355): each reduced case a module of its own through `check_bounds`: its verdict, its
# faults, and each call whose arguments hold a constant and whose result at the types is not concrete, with Julia's result
# at the constants (TraitWorld `ne8-locate`, FTA2_TRIAL).
#     FTA2_TRIAL=count|getprop|constprop julia --project=<TraitWorld> q1.jl
using TraitWorld
const B = TraitWorld.Bounds
cases = [
 # must pass (a field, an index, a destructuring whose type the constant gives)
 ("P1 addcolumn! reduced: two fields of two types", "struct Tab; names::Vector{String}; cols::Vector{Int}; end\nf(t::Tab, s::String) = (push!(t.names, s); push!(t.cols, 1); 0)"),
 ("P2 the control: two fields of one type", "struct Tab; names::Vector{String}; more::Vector{String}; end\nf(t::Tab, s::String) = (push!(t.names, s); 0)"),
 ("P3 nlstage! reduced: 1:c.maxiters", "struct C; maxiters::Int; x::Vector{Float64}; name::String; end\nf(c::C) = (n = 0; for k in 1:c.maxiters; n += k; end; n)"),
 ("P4 a tuple's index", "f(v::Vector{Int}, t::Tuple{Int,String}) = (push!(v, t[1]); 0)"),
 ("P5 a destructuring", "f(v::Vector{Int}, t::Tuple{Int,String}) = ((a, b) = t; push!(v, a); 0)"),
 ("P6 a named tuple's field", "f(v::Vector{Int}, t::@NamedTuple{a::Int, b::String}) = (push!(v, t.a); 0)"),
 ("P7 a named tuple's index by name", "f(v::Vector{Int}, t::@NamedTuple{a::Int, b::String}) = (push!(v, t[:a]); 0)"),
 ("P8 a type's own getproperty (Base.Complex's fields read by a foreign one)", "f(v::Vector{Int}, r::UnitRange{Int}) = (push!(v, r.start); 0)"),
 ("P9 a destructured pair", "f(v::Vector{Int}, p::Pair{Int,String}) = ((a, b) = p; push!(v, a); 0)"),
 # must refuse (the constant names the field that no method takes)
 ("R1 the wrong field", "struct Tab; names::Vector{String}; cols::Vector{Int}; end\nf(t::Tab, s::String) = (push!(t.cols, s); 0)"),
 ("R2 the wrong index", "f(v::Vector{Int}, t::Tuple{Int,String}) = (push!(v, t[2]); 0)"),
 ("R3 a union field", "struct Tab; y::Union{Int,String}; z::Float64; end\nf(v::Vector{Int}, t::Tab) = (push!(v, t.y); 0)"),
 ("R4 a wrong field at an own function", "struct Tab; a::Int; b::String; end\ng(x::Int) = x\nf(t::Tab) = g(t.b)"),
 # what a raise at the constants says
 ("X1 a field that is not there", "struct Tab; a::Int; b::String; end\nf(t::Tab) = (t.nofield; 0)"),
 ("X2 an index past the end", "f(t::Tuple{Int,String}) = (t[3]; 0)"),
]
println("FTA2_TRIAL=", get(ENV, "FTA2_TRIAL", ""))
for (i, (lab, src)) in enumerate(cases)
    M = include_string(Main, string("module Q1_", i, "\nusing TraitWorld\n@trait_module\nexport f\n", src, "\nend\n"))
    empty!(B.CONST_ROWS)
    r = Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, Symbol("Q1_", i)))
    println(lab, "  =>  ", join((v.verdict for v in r.verdicts), ","))
    for v in r.verdicts, f in v.faults; println("      ", f.kind, ": ", first(string(f.what), 220)); end
    for row in B.CONST_ROWS; println("      const: ", row[2], ": at the types ", row[3], ", at the constants ", row[4]); end
end
println("tripwire ", B.tripwire())
exit(0)
