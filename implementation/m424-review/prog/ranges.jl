# m424-review (E-816): the worlds of the code instances of `f` (a bound at a set) and `g` (a bound that is a parameter), first
# with runs only, then after reflection for an older world (finding 466).   ranges.jl
using TraitWorld
@trait Q
struct Foo{T<:Q} end
struct Col{E,V<:AbstractVector{<:E}} end
struct HT; x::Int; end
f(x) = Foo{typeof(x)}; g(x) = Col{Q,Vector{typeof(x)}}
w = [Base.get_world_counter()]; @implement Q HT
push!(w, Base.get_world_counter()); delete_membership(Q, HT)
push!(w, Base.get_world_counter()); @implement Q HT
push!(w, Base.get_world_counter()); want = ("raises", "made", "raises", "made")
function show_cis(n, h)
    c = Base.method_instance(h, (HT,)).cache
    while true
        r = c.rettype === Union{} ? "raises" : c.rettype === Type ? "left to the run" : "made"
        bad = [k - 1 for k in 1:4 if c.min_world <= w[k] <= c.max_world && r != want[k] && r != "left to the run"]
        println("  ", n, ": ", rpad(r, 16), Int(c.min_world), " to ", c.max_world == typemax(UInt) ? "now" : Int(c.max_world), isempty(bad) ? "" : "   WRONG in w$(bad)")
        isdefined(c, :next) || break; c = c.next
    end
end
println("worlds: ", Int.(w))
for (n, h) in (("f", f), ("g", g)); println(n, " run: ", [try Base.invoke_in_world(v, h, HT(1)); "made" catch; "raises" end for v in w]); end
show_cis("f", f); show_cis("g", g)
for h in (f, g), v in w; Base.return_types(h, (HT,); world = v); end
println("after return_types in each world:"); show_cis("f", f); show_cis("g", g)
