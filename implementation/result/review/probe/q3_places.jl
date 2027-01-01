# Question 3: the same wrong value (`gsz` declared `Int`, the member gives 1.5 or "a"), at the places where trait code calls the operation. "raises" or the value the code goes on with.
using TraitWorld
module M
using TraitWorld
@trait_module
@trait Grow begin
    gsz(x::Grow)::Int
end
struct Held; x::Any; end; gsz(h::Held; by = 0) = h.x
@implement Grow Held
struct Other; x::Any; end; gsz(h::Other) = h.x
@implement Grow Other
struct NoMember; end; gsz(::NoMember) = 0
# written in trait code, types known
call(v::Vector{Held}) = (n = 0; for x in v; n += gsz(x); end; n)
compr(v::Vector{Held}) = sum([gsz(x) for x in v])
gen(v::Vector{Held}) = sum(gsz(x) for x in v)
compr1(v::Vector{Held}) = sum([gsz(x) + 0 for x in v])
compr_trait(v::Vector{Grow}) = sum([gsz(x) for x in v])
mapped(v::Vector{Held}) = sum(map(gsz, v))
mapped_do(v::Vector{Held}) = sum(map(x -> gsz(x), v))
bcast(v::Vector{Held}) = sum(gsz.(v))
bcast_trait(v::Vector{Grow}) = sum(gsz.(v))
bcast1(v::Vector{Held}) = sum(gsz.(v) .+ 0)
reduced(v::Vector{Held}) = mapreduce(gsz, +, v)
kwcall1(v::Vector{Held}) = gsz(v[1]; by = 1) + 0
kw_trait(v::Vector{Grow}) = gsz(v[1]; by = 1) + 0
union1(v::Vector{Union{Held,NoMember}}) = gsz(v[1]) + 0
union2(v::Vector{Union{Held,Other}}) = gsz(v[1]) + 0
anyv(v::Vector{Any}) = gsz(v[1]) + 0
latest(v::Vector{Held}) = invokelatest(gsz, v[1]) + 0
inv(v::Vector{Held}) = invoke(gsz, Tuple{Held}, v[1]) + 0
splatv(v::Vector{Held}) = gsz(v...) + 0
task(v::Vector{Held}) = fetch(Threads.@spawn gsz($(v[1]))) + 0
viafun(v::Vector{Held}) = ((f, x) -> f(x))(gsz, v[1]) + 0
comp(v::Vector{Held}) = (identity ∘ gsz)(v[1]) + 0
trycatch(v::Vector{Held}) = (r = try gsz(v[1]) catch; 0 end; r)
const H = Held(1.5); const TOP = try gsz(H) catch e; nameof(typeof(e)) end
end
t(f, a) = try; r = Base.invokelatest(f, a); "goes on with $(repr(r))" catch e; "raises " * first(replace(sprint(showerror, e), "\n" => " "), 90) end
v = M.Held[M.Held(1.5)]; g = M.Grow[M.Held(1.5)]; u = Union{M.Held,M.NoMember}[M.Held(1.5)]; w = Union{M.Held,M.Other}[M.Held(1.5)]
for (n, a) in [:call => v, :compr => v, :gen => v, :compr1 => v, :compr_trait => g, :mapped => v, :mapped_do => v, :bcast => v, :bcast_trait => g, :bcast1 => v, :reduced => v, :kwcall1 => v, :kw_trait => g,
               :union1 => u, :union2 => w, :anyv => Any[M.Held(1.5)], :latest => v, :inv => v, :splatv => v, :task => v, :viafun => v, :comp => v, :trycatch => v]
    println(rpad(n, 14), t(getglobal(M, n), a))
end
println(rpad("top level", 14), M.TOP)
# a method with a trait in its signature, in a plain module (`Main`), and the functions inside it
loop(ss::Vector{M.Grow}) = (n = 0; for s in ss; n += M.gsz(s); end; n)
inner(ss::Vector{M.Grow}) = (n = 0; foreach(s -> (n += M.gsz(s)), ss); n)
compr2(ss::Vector{M.Grow}) = sum([M.gsz(s) + 0 for s in ss])
sorted(ss::Vector{M.Grow}) = maximum(s -> M.gsz(s) + 0, ss)
for f in (loop, inner, compr2, sorted); println("Main.", rpad(f, 9), t(f, g)); end
