# w336b (open issue 347): where nsp347.jl's 1.5 comes from once no cache entry serves FW: a top-level block with a loop
# (compiled as a thunk, inferred before the member's check), against the same calls interpreted, and in a function.
#     julia --project=<TraitWorld> thunk.jl <loop|plain|func|loopnoinline>
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))
run1(f, x) = try repr(f(x)) catch e; "raised " * first(sprint(showerror, e), 60) end
@noinline run1n(f, x) = try repr(f(x)) catch e; "raised " * first(sprint(showerror, e), 60) end
function func()
    for i in 1:1; end
    return run1(nspf, 3)
end
function func2()                  # the same without run1's try
    for i in 1:1; end
    return nspf(3)
end
answer() = let r = get(TraitWorld._CHECKED, (FW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
function funca(n)                  # func with an argument: its instance is not the unspecialized one
    for i in 1:1; end
    return run1(nspf, n)
end
const way = ARGS[1]
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 400)
function cis(f, tt)                # the CodeInstances of f's instance at tt: their worlds
    out = String[]
    for mi in Base.specializations(only(methods(f)))
        mi isa Core.MethodInstance && mi.specTypes == Tuple{typeof(f), tt.parameters...} || continue
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            push!(out, string("[", Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : Int(ci.max_world), "]"))
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    join(out, " ")
end
if way == "loop"
    for i in 1:1; end
    println("thunk loop: ", run1(nspf, 3), "; again ", run1(nspf, 3))
elseif way == "loopnoinline"
    for i in 1:1; end
    println("thunk loopnoinline: ", run1n(nspf, 3), "; again ", run1n(nspf, 3))
elseif way == "func"
    println("thunk func: ", func(), "; FW at Grow then ", answer(), "; again ", func(), "; FW at Grow then ", answer())
elseif way == "funca"
    println("thunk funca: ", funca(3), "; FW at Grow then ", answer(), "; again ", funca(3), "; funca's CIs ", cis(funca, Tuple{Int}))
elseif way == "functhen"
    println("thunk functhen: ", func(), "; FW at Grow then ", answer())
elseif way == "func2"
    println("thunk func2: ", func2(), "; again ", func2())
end
way == "functhen" && println("thunk functhen: then, invokelatest ", run1(_ -> Base.invokelatest(func), 0), "; func's CIs ", cis(func, Tuple{}))
way == "plain" && println("thunk plain: ", run1(nspf, 3), "; again ", run1(nspf, 3))
println("thunk after: func's CIs ", cis(func, Tuple{}), "; run1's CIs ", cis(run1, Tuple{typeof(nspf), Int}), "; nspf's CIs ", cis(nspf, Tuple{Int}),
        "; run1 typed ", flat(code_typed(run1, (typeof(nspf), Int))[1]))
