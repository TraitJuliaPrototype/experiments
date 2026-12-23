# The review of m368 (E-850): subtyping, intersection and the identity of types at sets, against the oracle.
#     types.jl <first seed> <trials>      (each trial has its own seed: two builds see the same trials)
# APPL   a value's type under a signature: Julia's answer is not the oracle's.      SPAR  its static parameter is not the oracle's.
# LOST   a value's type under both signatures and not under their intersection (LOSTC: made in the could-join mode).
# ENV    the intersection fixes a static parameter at a value that some common argument type does not have (inference reads it as a constant).
# UNSND  A <: B, and an argument type under A is not under B.                       SYM   the two orders of an intersection are not equal (count).
# IDENT  two applications are one object, and the declared types differ, or the reverse (IDENTC: made in the could-join mode).
using TraitWorld, Random
include(joinpath(@__DIR__, "oracle.jl")); using .Oracle; include(joinpath(@__DIR__, "defs.jl"))
const nm = (sets = [:PP, :QQ, :RR], conc = CONC, abs = ABS)
ty(s) = Core.eval(Main, Meta.parse(s))
isect(@nospecialize(a), @nospecialize(b)) = (r = ccall(:jl_type_intersection_with_env, Any, (Any, Any), a, b)::Core.SimpleVector; (r[1], r[2]))
function isect_could(@nospecialize(a), @nospecialize(b))
    l = ccall(:jl_set_membership_could, Cint, (Cint,), 1); r = ccall(:jl_type_intersection, Any, (Any, Any), a, b); ccall(:jl_set_membership_could, Cint, (Cint,), l); r
end
function apply_could(@nospecialize(h), @nospecialize(p))
    l = ccall(:jl_set_membership_could, Cint, (Cint,), 1); r = ccall(:jl_apply_type1, Any, (Any, Any), h, p); ccall(:jl_set_membership_could, Cint, (Cint,), l); r
end
const cnt = Dict{String,Int}(); say(k, xs...) = (cnt[k] = get(cnt, k, 0) + 1; println(k, " ", xs...))
hastype(v) = (v[1] == :app && v[2] == :Type) || (v[1] == :tup && any(hastype, v[2:end]))
envof(a, V) = (r = ccall(:jl_type_intersection_with_env, Any, (Any, Any), V, a)::Core.SimpleVector; r[2])
function trial(id, w)
    r = MersenneTwister(id); n = rand(r, 1:2)
    a = gensig(r, nm, n); b = gensig(r, nm, n); A = ty(sigtype(a)); B = ty(sigtype(b))
    vs = [[argtypes(r, w, nm, a, n) for _ in 1:12]; [argtypes(r, w, nm, b, n) for _ in 1:12]]
    I, envI = isect(A, B); J, _ = isect(B, A); C1 = isect_could(A, B); C2 = isect_could(B, A); AB = A <: B; BA = B <: A
    I == J || (cnt["SYM"] = get(cnt, "SYM", 0) + 1)
    hd() = "trial $id  A = $(sigtype(a))  B = $(sigtype(b))"
    for v in vs
        VT = ty("Tuple{" * join(src.(v), ",") * "}"); vsrc_ = join(src.(v), ", "); cnt["values"] = get(cnt, "values", 0) + 1
        ina, sa = apply_sig(w, a, v); inb, sb = apply_sig(w, b, v)
        (VT <: A) == ina || say("APPL", hd(), " | at $vsrc_: A oracle $ina")
        (VT <: B) == inb || say("APPL", hd(), " | at $vsrc_: B oracle $inb")
        for (S, s, ins, sv, l) in ((A, a, ina, sa, "A"), (B, b, inb, sb, "B"))
            (ins && VT <: S && !isempty(s.vars)) || continue
            e = envof(S, VT)
            for k in eachindex(s.vars); (sv[k] === nothing || hastype(sv[k])) && continue
                x = e[k]; x isa TypeVar && continue
                x === ty(src(sv[k])) || say("SPAR", hd(), " | at $vsrc_: $l's $(s.vars[k][1]) = $x, oracle $(src(sv[k]))")
            end
        end
        if ina && inb
            cnt["both"] = get(cnt, "both", 0) + 1
            VT <: I || say("LOST", hd(), " | $vsrc_ not in $I"); VT <: J || say("LOST", hd(), " | $vsrc_ not in $J (B, A)")
            VT <: C1 || say("LOSTC", hd(), " | $vsrc_ not in $C1"); VT <: C2 || say("LOSTC", hd(), " | $vsrc_ not in $C2 (B, A)")
            for k in eachindex(b.vars); (sb[k] === nothing || hastype(sb[k])) && continue
                x = envI[k]; (x isa TypeVar || !(x isa Type) || Base.has_free_typevars(x)) && continue
                x === ty(src(sb[k])) || say("ENV", hd(), " | B's $(b.vars[k][1]) = $x in $I, at $vsrc_ it is $(src(sb[k]))")
            end
        end
        AB && ina && !inb && say("UNSND", hd(), " | A <: B, $vsrc_ in A alone"); BA && inb && !ina && say("UNSND", hd(), " | B <: A, $vsrc_ in B alone")
    end
    for _ in 1:4
        x = closed(r, nm); y = rand(r) < 0.5 ? closed(r, nm) : x[1] == :u ? U(x[3], x[2]) : U(x, closed(r, nm, 0))
        for H in ("Vector", "Bx")
            X = ty("$H{$(src(x))}"); Y = ty("$H{$(src(y))}"); cnt["ids"] = get(cnt, "ids", 0) + 1
            (X === Y) == deq(w, x, y) || say("IDENT", "trial $id $H{$(src(x))} is $H{$(src(y))}: $(X === Y), declared $(deq(w, x, y))")
            (X == Y) == deq(w, x, y) || say("IDENT==", "trial $id $H{$(src(x))} == $H{$(src(y))}: $(X == Y), declared $(deq(w, x, y))")
            hash(X) == hash(Y) || X != Y || say("HASH", "trial $id $H{$(src(x))} == $H{$(src(y))}, other hashes")
        end
        # a new type constructor's applications made first in the could-join mode
        P = Symbol("G", id, "_", rand(r, UInt16)); Core.eval(Main, :(struct $P{T} end)); G = Core.eval(Main, P); ex, ey = ty(src(x)), ty(src(y))
        X = apply_could(G, ex); Y = apply_could(G, ey)
        (X === Y) == deq(w, x, y) || say("IDENTC", "trial $id $(src(x)) and $(src(y)): one object $(X === Y), declared $(deq(w, x, y))")
        (X === Base.invokelatest(Core.apply_type, G, ex)) && (Y === Base.invokelatest(Core.apply_type, G, ey)) || say("IDENTC", "trial $id $(src(x)) or $(src(y)): made in the mode, another object after it")
    end
end
function main(first, count)
    w = newworld(); err = 0
    for id in first:first+count-1
        try Base.invokelatest(trial, id, w) catch e; e isa InterruptException && rethrow(); err += 1; println("ERR trial $id ", first_line(e)); end
    end
    println("types: seeds $first to $(first + count - 1), errors $err ", join(["$k $(cnt[k])" for k in sort!(collect(keys(cnt)))], " "))
end
first_line(e) = split(sprint(showerror, e), '\n')[1]
main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
