# the set at several places, with the member's own methods and a default beside: direct, compiled, run-time and wide callers, each warmed
# before the join, while the member is in, and after it leaves, against a function defined afresh (cold)
using TraitWorld
at(f, x...) = try Base.invokelatest(f, x...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : nameof(typeof(e)) end
ev(s) = Core.eval(Main, Meta.parse(s)); const bad = Ref(0); const calls = Ref(0)
D = [["(::P, ::P)"], ["(::P, ::P)", "(::J, ::J)"], ["(::P, ::P)", "(::J, ::M)"], ["(::P, ::P)", "(::M, ::J)", "(::Any, ::Any)"], ["(::P, ::P)", "(::Any, ::Any)"], ["(::P, ::P)", "(::Any, ::P)"], ["(::Z, ::P)", "(::P, ::P)"],
  ["(::Z, ::P)", "(::P, ::Z)"], ["(::Z, ::P)", "(::J, ::Any)"], ["(::P, ::P)", "(::J, ::P)"], ["(::T, ::S) where {T<:P,S<:P}", "(::J, ::J)", "(::Any, ::Any)"], ["(::T, ::T) where {T<:P}", "(::Any, ::Any)"], ["(::P, ::Vector{<:P})", "(::J, ::Vector{J})", "(::Any, ::Any)"],
  ["(::P, ::Union{P,Int})", "(::J, ::J)", "(::Any, ::Any)"], ["(@nospecialize(a::P), @nospecialize(b::P))", "(::J, ::J)", "(::Any, ::Any)"], ["(@nospecialize(a::P), @nospecialize(b::P))", "(::J, ::M)"]]
A = ["M(),J()", "J(),M()", "J(),J()", "M(),M()", "M(),J[]", "J(),J[]", "J(),M[]"]; n = 0
for ms in D, how in ("P", "Z"), warm in (true, false)
    global n += 1; k = string(n); r(s) = replace(s, r"\b(Z|P|M|J)\b" => x -> x * k)
    for t in ("P", "Z"); ev("@trait $t$k"); end; ev("struct M$k end"); ev("struct J$k end"); ev("@implement P$k Z$k"); ev("@implement Z$k M$k")
    mk(f) = (for (i, m) in enumerate(ms); ev(f * r(replace(m, r"where" => "where")) |> s -> (occursin(" where ", s) ? s : s) * " = $i"); end)
    mk("F$k"); for (i, a) in enumerate(A); ev("S$(k)_$i(a, b) = F$k(a, b)"); end; ev("W$k(a, b) = F$k(a[], b[])"); ev("Q$k(a, b) = F$k(a[], b)"); ev("R$k(v::Vector{Any}) = F$k(v...)")
    vals = [ev("(" * r(a) * ",)") for a in A]; Pk = ev("P$k")
    function round(name, look = true)
        look || return
        mk("C$(k)$name")
        for (i, v) in enumerate(vals)
            want = at(ev("C$(k)$name"), v...); g = Any[at(ev("F$k"), v...), at(ev("S$(k)_$i"), v...), at(ev("W$k"), Ref{Any}(v[1]), Ref{Any}(v[2])), at(ev("R$k"), Any[v...]), at(ev("Q$k"), Ref{Any}(v[1]), v[2])]
            v[1] isa Pk && push!(g, at(ev("Q$k"), Ref{Pk}(v[1]), v[2])); v[1] isa Pk && v[2] isa Pk && push!(g, at(ev("W$k"), Ref{Pk}(v[1]), Ref{Pk}(v[2])))
            calls[] += length(g); all(==(want), g) || (bad[] += 1; println("STALE ", ms, " J in $how, warmed $warm, $name, ($(A[i])): want ", want, " got ", (g...,)))
        end
    end
    round("a", warm); ev("@implement $how$k J$k"); round("b", warm); round("c", true); ev("delete_membership($how$k, J$k)"); round("d"); ev("@implement $how$k J$k"); round("e")
end
println("calls ", calls[], ", stale ", bad[])
