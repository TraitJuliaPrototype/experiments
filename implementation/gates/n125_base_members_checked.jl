# Gate (traits §10.4, §5.10, §4.5; facts §2.1; open issue 314): the member check reads the contract of Base's sets
# whose contract is the declared signatures that name them (`Base.Equatable`, `Base.BoolLike`) as it reads a trait's.
# In a session with the library loaded:
# - a method at `Equatable` called with Base's pattern members (`Rational{S}`, `Complex{S}` of Base's numbers) computes
#   plain Julia's result (the same `==` called directly, which no trait reaches);
# - every declared membership of Base's sets passes its member check: `../w198/basemembers.jl` reads every entry in
#   force of the open sets of Core, Base and the library's BaseTraits from the runtime (none pinned here), expands each
#   member to concrete types and runs the member hook and the membership's check at each pair; every entry is reached
#   by a pair;
# - a member whose `==` may be `missing` is refused where `Equatable` is reached through a supertrait (`@trait Key <:
#   Base.Equatable`): at its declaration, and at a family's member's first use.
#     julia --project=<TraitWorld> n125_base_members_checked.jl
# project: TraitWorld
include(normpath(joinpath(@__DIR__, "..", "w198", "basemembers.jl")))
fails = String[]

# 1. Base's pattern members at a method at `Equatable`
f(x::Base.Equatable) = x == x
g(x::Base.Equatable, y::Base.Equatable) = x == y
for v in (1 // 2, big(1) // 3, true // true, 1 + 2im, Complex(1 // 2, 1 // 3), Complex(big(1.5), big(2.0)), 1, 1.5)
    plain = v == v
    r = try Base.invokelatest(f, v) catch e; e end
    println("f(", repr(v), "): ", r isa Exception ? first(replace(sprint(showerror, r), '\n' => ' '), 200) : r, "; plain ", plain)
    r === plain || push!(fails, "f($(repr(v))) is $(r isa Exception ? typeof(r) : repr(r)), plain Julia's $(plain)")
end
for (a, b) in ((1 // 2, 2 // 4), (1 + 2im, 1 + 2im), (1 // 2, 0.5))
    plain = a == b
    r = try Base.invokelatest(g, a, b) catch e; e end
    r === plain || push!(fails, "g($(repr(a)), $(repr(b))) is $(r isa Exception ? typeof(r) : repr(r)), plain Julia's $(plain)")
end

# 2. every declared membership of Base's sets
pairs = base_member_pairs()
hook_failed, check_failed, _ = run_base_member_checks(pairs; quiet = true)
u = uncovered_entries(pairs)
eqfam = count(q -> q.set === Base.Equatable && q.pattern isa UnionAll, pairs)
println("pairs ", length(pairs), "; at Equatable by a family ", eqfam, "; hook failed ", length(hook_failed),
        "; check failed ", length(check_failed), "; entries no pair reaches ", length(u))
length(pairs) >= 100 || push!(fails, "only $(length(pairs)) pairs: the enumeration of Base's memberships tests too little")
eqfam >= 2 || push!(fails, "no family member of Equatable among the pairs: the gate tests nothing of open issue 314")
isempty(u) || push!(fails, "entries no pair reaches: " * join(u, "; "))
isempty(hook_failed) || push!(fails, "the member hook fails at $(length(hook_failed)) pairs, among them " *
    join(["$(q.member) at $(q.set)" for q in first(hook_failed, 4)], ", "))
isempty(check_failed) || push!(fails, "the membership's check fails at $(length(check_failed)) pairs, among them " *
    join(["$(q.member) at $(q.instance === nothing ? q.set : q.instance)" for q in first(check_failed, 4)], ", "))

# 3. `Equatable` through a supertrait: a fault refused
module N125
using TraitWorld
@trait Key <: Base.Equatable
struct Exact; x::Int; end
Base.:(==)(a::Exact, b::Exact) = a.x == b.x
struct Fuzzy; x::Float64; end
Base.:(==)(a::Fuzzy, b::Fuzzy) = isnan(a.x) ? missing : a.x == b.x
struct KFam{T}; x::T; end
Base.:(==)(a::KFam, b::KFam) = a.x === b.x ? true : missing
keyself(x::Key) = x == x
end
ok(ex) = try Core.eval(N125, ex); nothing catch e; e end
r = ok(:(@implement Key Exact))
r === nothing || push!(fails, "@implement Key Exact (== a Bool) refused: $(first(sprint(showerror, r), 200))")
r = ok(:(@implement Key Fuzzy))
println("@implement Key Fuzzy: ", r === nothing ? "accepted" : first(replace(sprint(showerror, r), '\n' => ' '), 200))
(r isa ImplementError && occursin("==", sprint(showerror, r))) ||
    push!(fails, "@implement Key Fuzzy (== may be missing, Key <: Base.Equatable) is not refused naming `==`")
r = ok(:(@implement Key KFam{T} where T))
r === nothing || push!(fails, "@implement Key KFam{T} where T refused at its declaration: $(first(sprint(showerror, r), 200))")
r = try Base.invokelatest(N125.keyself, N125.KFam(1)) catch e; e end
println("keyself(KFam(1)): ", r isa Exception ? first(replace(sprint(showerror, r), '\n' => ' '), 200) : r)
(r isa ImplementError && occursin("==", sprint(showerror, r))) ||
    push!(fails, "KFam{Int64}'s first use at Key (== may be missing) is not refused naming `==`: $(r isa Exception ? typeof(r) : repr(r))")

isempty(fails) || error("n125_base_members_checked: " * join(fails, "; "))
println("n125_base_members_checked: OK")
