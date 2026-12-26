# pass-not-build.jl <case> : findings 662: the smallest functions that pass the bounds check and leave a call to dispatch. For each: the verdict, all the check
# lists for it (residuals, obligations), what `builds_ahead` says, how a call goes in a session. With `main` it is the program trim.sh builds (PROG=, CASE in MODE.jl).
using TraitWorld
module P
using TraitWorld
@enforce_fully_typed @trait_module
export f1, f2, f3, f4, f5, f6, f7, f8, f9
(f1(f::All{Function,Callable{Tuple{},V}}, v::Vector{V})::Vector{V}) where {V} = push!(v, f())      # get!(f, m, k)
(f2(f::Callable{Tuple{},V}, v::Vector{V})::Vector{V}) where {V} = push!(v, f())                    # the same without `Function`
f3(f::All{Function,Callable{Tuple{},Any}})::String = sprint(show, f())                        # section!(f, r, name)
f4(f::Callable{Tuple{},Any})::String = sprint(show, f())
f5(x)::String = sprint(show, x)                                                               # section!(r, name, x)
f6(n::Int)::String = try n > 0 ? "right" : throw(DomainError(n)) catch e; sprint(showerror, e) end
# f1 to f3 in a function too long to be inlined, as those of the packages are (Julia then compiles the body once, for the box)
@noinline (f7(f::All{Function,Callable{Tuple{},V}}, v::Vector{V})::Vector{V}) where {V} = push!(v, f())
@noinline (f8(f::Callable{Tuple{},V}, v::Vector{V})::Vector{V}) where {V} = push!(v, f())
@noinline f9(f::Callable{Tuple{},Any})::String = sprint(show, f())
end
using .P
const CALLS = (f1 = () -> f1(() -> 1.0, [2.0]), f2 = () -> f2(() -> 1.0, [2.0]), f3 = () -> f3(() -> 1.0), f4 = () -> f4(() -> 1.0), f5 = () -> f5(1.0), f6 = () -> f6(0), f7 = () -> f7(() -> 1.0, [2.0]), f8 = () -> f8(() -> 1.0, [2.0]), f9 = () -> f9(() -> 1.0))
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
if endswith(PROGRAM_FILE, "pass-not-build.jl")
    r = check_bounds(P); es = builds_ahead(P).entries
    for v in r.verdicts
        n = v.method.name; e = only(x for x in es if x.verdict.method === v.method)
        println("CASE\t", n, "\t", v.verdict, "\tbuilds_ahead: ", e.state)
        for f in unique(string, v.residuals); println("   residual\t", f.kind, "\t", one(f.what, 300)); end
        for o in unique(string, v.obligations); println("   obligation\t", one(o, 300)); end
        println("   session\t", try repr(CALLS[n]()) catch e; "RAISES " * one(sprint(showerror, e), 260) end)
    end
end
