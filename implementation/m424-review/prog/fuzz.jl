# m424-review (E-824): a type keeps whether an application in it asks (`applies_open_bounds`, `applies_param_bounds`). Random
# declarations (bounds at a set, by another parameter, lower; supertypes that name the declared type, up to three levels up)
# applied in every state of a membership. The module `A` applied the same types before, by a call and by a caller compiled
# with no member; a twin of the same declarations is applied first in that state, so that every bound is asked.
#      fuzz.jl <seed> <families> [app]      app: bounds may be applications of declared types (finding 470)
using TraitWorld, Random
const SEED = parse(Int, ARGS[1]); const NF = parse(Int, ARGS[2]); const APP = length(ARGS) > 2
@trait Q
struct HT end; struct HU end; @implement Q HU
const R = Xoshiro(SEED); pick(v) = rand(R, v)
const GROUND = ["HT", "HU", "Int", "Q", "Vector{HT}", "Vector{HU}", "Vector{Q}", "Nothing", "Tuple{HT,Int}", "Type{HT}", "Vector{Vector{HT}}", "Any", "Union{HT,Nothing}"]
struct Decl; name::String; n::Int; abs::Bool; text::String; end
function bound(prev, decls)
    b = ["", "", "<:Q", "<:Union{Nothing,Q}", "<:AbstractVector{<:Q}", "<:Real", ">:HU", "<:Tuple{Q,Vararg}"]
    for p in prev; append!(b, ["<:$p", "<:AbstractVector{<:$p}", ">:$p", "<:Union{$p,Nothing}"]); end
    APP && !isempty(decls) && !isempty(prev) && (d = pick(decls); push!(b, "<:Union{Nothing,$(d.name){$(join([pick(prev) for _ in 1:d.n], ","))}}"))
    pick(b)
end
function arg(ps, self, depth)
    o = ["HU", "Int", "Q", "Vector{HU}"]; append!(o, ps, ps, ps)
    depth > 0 && (push!(o, "Vector{$(pick(ps))}"); for _ in 1:3; push!(o, "$self{$(join([arg(ps, self, 0) for _ in ps], ","))}"); push!(o, "Vector{$self{$(join(ps, ","))}}"); push!(o, self); end)
    pick(o)
end
function family(k)
    ds = Decl[]
    for i in 1:rand(R, 2:5)
        n = rand(R, 1:3); ps = ["T", "S", "U"][1:n]; name = "D$(k)_$i"; bs = String[]
        for j in 1:n; push!(bs, ps[j] * bound(ps[1:j-1], ds)); end
        ab = filter(d -> d.abs, ds); sup = ""
        if !isempty(ab) && rand(R) < 0.85; d = last(ab); rand(R) < 0.3 && (d = pick(ab)); sup = " <: $(d.name){$(join([arg(ps, name, 1) for _ in 1:d.n], ","))}"; end
        a = i < 4 && rand(R) < 0.6
        push!(ds, Decl(name, n, a, "$(a ? "abstract type" : "struct") $name{$(join(bs, ","))}$sup end"))
    end
    ds
end
function module_of(ds)
    M = Module(gensym(:m)); for s in (:Q, :HT, :HU); Core.eval(M, :(const $s = $(getglobal(Main, s)))); end
    ok = String[]
    for d in ds; haskey(ENV, "SHOW") && (println("D ", d.text); flush(stdout)); try Core.eval(M, Meta.parse(d.text)); push!(ok, d.name) catch e; e isa Union{TypeError,UndefVarError,ErrorException} || rethrow() end; end
    M, ok
end
t(f) = try f(); :made catch e; e isa TypeError ? :raises : Symbol(typeof(e)) end
ev(M, ex) = t(() -> Core.eval(M, ex))
const STATES = ["member" => () -> Core.eval(Main, :(@implement Q HT)), "ended" => () -> Core.eval(Main, :(delete_membership(Q, HT))), "again" => () -> Core.eval(Main, :(@implement Q HT))]
const work = []
# scouts of the same declarations find the applications whose answer the membership changes
const fams = []; act!(i) = STATES[i][2]()
for k in 1:NF
    ds = family(k); S, ok = module_of(ds); isempty(ok) && continue
    apps = String[]
    for d in ds, _ in 1:25
        d.name in ok || continue
        s = "$(d.name){$(join([pick(GROUND) for _ in 1:d.n], ","))}"
        rand(R) < 0.4 && (s = pick(["Vector{$s}", "Tuple{$s,Int}", "Union{Nothing,$s}", "Type{<:$s}", "NTuple{2,$s}", "Pair{$s,Vector{$s}}"]))
        push!(apps, s)
    end
    apps = unique(apps); push!(fams, (ds, ok, apps, [ev(S, Meta.parse(a)) for a in apps]))
end
act!(1)
Base.invokelatest() do
    for (ds, ok, apps, none) in fams
        S, = module_of(ds); flips = [ev(S, Meta.parse(a)) for a in apps] .!= none
        keep = [apps[flips]; first(apps[.!flips], 3)]; keep = first(keep, 14)
        A, = module_of(ds); ex = Meta.parse.(keep); push!(work, (ds, A, ok, keep, ex, [Core.eval(A, :(() -> $e)) for e in ex], [module_of(ds) for _ in 1:4]))
    end
end
act!(2)
nbad = 0; count_ = Dict{Any,Int}()
function check(i, state)
    global nbad
    for (ds, A, ok, apps, ex, fs, twins) in work
        T, tok = twins[i]; tok == ok || (println("  twin differs ", ok, tok); continue)
        for j in eachindex(ex)
            want = ev(T, ex[j]); old = t(() -> Base.invokelatest(fs[j])); run = ev(A, ex[j])
            count_[(state, want)] = get(count_, (state, want), 0) + 1
            old == want && run == want && continue
            nbad += 1; nbad > 12 && continue
            println("  WRONG ", state, " ", apps[j], ": want ", want, ", old caller ", old, ", applied ", run); foreach(d -> println("      ", d.text), ds); flush(stdout)
        end
    end
end
Base.invokelatest(check, 1, "none"); for (i, (s, act)) in enumerate(STATES); act(); Base.invokelatest(check, i + 1, s); end
println("seed ", SEED, ": ", length(work), " families, ", sum(length(w[4]) for w in work), " applications; ", count_[("member", :made)] - get(count_, ("ended", :made), 0), " change with the membership", "; wrong ", nbad, nbad == 0 ? "  right" : "  WRONG")
