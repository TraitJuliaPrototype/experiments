# kept.jl <seed> <steps>: a session's kept check after edits. One program of nine routes, each from a source of its own to the same call `loud`, whose method at a `Cat` holds a call that no build resolves.
# A step edits a source or two (a method redefined, a table's element, a global; or the method at a `Cat` made good or bad again) and asks the check. The right answer is known
# without a check: refused exactly where a route in use brings a `Cat`. `FRESH=1`: each question from nothing, the control
using TraitWorld, Random; const TW = TraitWorld
module P
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
for (T, k) in ((:Dog, 4), (:Pet, 40), (:Cat, 60))
    @eval begin
        struct $T{X}; x::X; end
        legs(p::$T{X}) where {X} = $k
        @implement Animal $T{X} where {X}
    end
end
loud(d::Dog{T}) where {T} = 1 + sizeof(T); loud(d::Pet{T}) where {T} = 41 + sizeof(T); loud(d::Cat{T}) where {T} = (OPEN[] + 1)::Int
const OPEN = Ref{Any}(1)
both(@nospecialize(x))::Int = loud(x::Animal)
const HOLD = Ref{Any}(nothing); const TABLE = Any[Dog(1), Dog(1)]; const DICT = Dict{Symbol,Any}(:a => Dog(1)); global GLOB::Any = Dog(1); const IDD = IdDict{Any,Any}(1 => Dog(1))
mutable struct Slot; a::Any; end
const DEEP = Slot((1, Slot(Dog(1))))
s1(n) = Dog(n); s2(n) = Dog(n); s3(n) = Dog(n); s4(n) = Dog(n); s5(n) = Dog(n)
@noinline mid(n) = s2(n)
@noinline pick(k::Int, n) = k == 3 ? s3(n) : Dog(n)
r1(n) = (HOLD[] = s1(n); both(HOLD[]))
r2(n) = (s = Slot(nothing); s.a = mid(n); both(s.a))
r3(n) = (v = Any[]; push!(v, pick(3, n)); both(v[1]))
r4(n) = (t = Task(() -> s4(n)); schedule(t); both(fetch(t)))
r5(n) = try; throw(Slot(s5(n))); catch e; both((e::Slot).a); end
r6(n) = both(TABLE[n + 1])
r7(n) = both(DICT[:a])
r8(n) = both(GLOB)
r9(n) = both(((DEEP.a::Tuple)[2]::Slot).a) + both(IDD[1])
main(args::Vector{String})::Int = (n = length(args); r1(n) + r2(n) + r3(n) + r4(n) + r5(n) + r6(n) + r7(n) + r8(n) + r9(n))
other(args::Vector{String})::Int = (n = length(args); r1(n) + r3(n) + r6(n))
end
rng = Xoshiro(parse(Int, ARGS[1])); fresh = get(ENV, "FRESH", "") == "1"
have = fill(:Dog, 11); off = falses(5); hascat = false
used = Dict(:main => 1:11, :other => [1, 3, 6, 7]); names9 = [1, 2, 3, 4, 5, 6, 6, 7, 8, 9, 9]
let hascat = false, wrong = 0, asked = 0, refusals = 0, trail = String[]
for step in 1:parse(Int, ARGS[2])
    for _ in 1:rand(rng, 1:2)
        k = rand(rng, 1:12); M = rand(rng, (:Dog, :Pet, :Cat, :Dog, :Pet)); X = rand(rng, (:n, Int8(3), 1.5))
        push!(trail, "$k:$M")
        if k <= 5; Core.eval(P, :($(Symbol(:s, k))(n) = $M($X))); have[k] = M
        elseif k <= 7; Core.eval(P, :(TABLE[$(k - 5)] = $M(1))); have[k] = M
        elseif k == 8; Core.eval(P, :(DICT[:a] = $M(1))); have[k] = M
        elseif k == 9; Core.eval(P, :(global GLOB = $M(1))); have[k] = M
        elseif k == 10; Core.eval(P, :((DEEP.a[2]::Slot).a = $M(1))); have[k] = M
        elseif k == 11; Core.eval(P, :(IDD[1] = $M(1))); have[k] = M
        elseif hascat; Core.eval(P, :(loud(d::Cat{T}) where {T} = (OPEN[] + 1)::Int)); hascat = false
        else; Core.eval(P, :(loud(d::Cat{T}) where {T} = 61)); hascat = true; end
    end
    for f in shuffle(rng, [:main, :other])
        rand(rng) < 0.3 && continue
        fresh && TW._drop_kept_checks!()
        r = Base.invokelatest(fully_typed, getglobal(P, f), (Vector{String},)); ok = isfullytyped(r); want = hascat || !any(i -> have[i] === :Cat, used[f])
        asked += 1; refusals += !want
        ok === want || (wrong += 1; println("WRONG step $step $f: check says ", ok ? "accepted" : "refused", ", have $have hascat $hascat; last edits ", join(last(trail, 4), " "), ok ? "" : " | " * first(replace(sprint(show, MIME("text/plain"), r), r"\s+" => " "), 300)))
    end
end
println("SUM asked $asked refusals wanted $refusals wrong $wrong")
end
