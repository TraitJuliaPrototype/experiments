# m510-review (E-895), ../m510/images.jl with sets of the image's own: the callers of pkgs/callers.jl in package images, the family and the element's membership in others or in the
# session, in every order.      images.jl <step>...
# A step is a package to load, or `fam` / `elt`: the declaration in the session. After each step every caller loaded is asked,
# and a new one (FLow declares the family at Q0, a set that FJoin puts in Q); in the end again in every older world.
using TraitWorld, FTypes
const SRC = Dict("fam" => (:(@implement Q Bx{T} where {T<:R}), :(@implement R Bx{T} where {T<:R})), "elt" => (:(@implement R HT),))
const FAM = ("fam", "FFam", "FBoth", "FUseFam", "FUseBoth", "FLowJoin", "FOwn", "FOwnQ", "FOwnP", "FUseOwn", "FOwnE"); const ELT = ("elt", "FElt", "FBoth", "FUseBoth", "FLowJoin", "FOwn", "FOwnR", "FOwnE")
fam = elt = false; low = Set{String}(); bad = n = 0; users = Module[]; log = Any[]
ask(f) = try r = f(); r isa Type ? "T" : string(r) catch e; e isa TypeError || e isa MethodError ? "raises" : string(typeof(e)) end
ask(f, w) = ask(() -> Base.invoke_in_world(w, f))
want(held) = held ? "true true T T 1 1 1 true true T 1 1 1" : "false false raises raises 2 raises raises false false raises 2 raises raises"
function show_(what, got, w)
    global n += 1; got == w && return; global bad += 1; println("  WRONG ", join(ARGS, " "), ": ", what, ": ", got, ", wanted ", w)
end
function box(M, f, held) # the value the callers h1, h2 read
    M.BOX[] = !held ? 2.0 : f === M.h1 ? Core.eval(M, :(Fi{T1}(1))) : f === M.h2 ? Core.eval(M, :(Fi{T2}[])) : M.BOX[]
end
answers(M, held) = join([(box(M, f, held); ask(() -> Base.invokelatest(f))) for f in M.FS], " ")
for s in ARGS
    haskey(SRC, s) ? foreach(x -> Core.eval(Main, x), SRC[s]) : (m = Base.require(Main, Symbol(s)); isdefined(m, :FS) && push!(users, m))
    s in ("FLow", "FJoin") && push!(low, s); global fam |= s in FAM || length(low) == 2; global elt |= s in ELT; held = fam && elt; push!(log, (Base.get_world_counter(), length(users), held))
    foreach(M -> show_("$M after $s", Base.invokelatest(answers, M, held), want(held)), users)
    New = Core.eval(Main, :(module $(gensym(:New)); using TraitWorld, FTypes; include($(joinpath(@__DIR__, "pkgs", "callers.jl"))); end))
    show_("new after $s", Base.invokelatest(answers, New, held), want(held))
end
for (w, k, held) in log, M in users[1:k]

    show_("$M in the world of step $w", join([(Base.invokelatest(box, M, f, held && fam && elt); ask(f, w)) for f in M.FS], " "), want(held))
end
println(rpad(join(ARGS, " "), 40), " asked ", n, ", wrong ", bad, bad == 0 ? "  right" : "  WRONG")
