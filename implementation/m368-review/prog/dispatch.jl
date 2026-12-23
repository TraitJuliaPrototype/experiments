# The review of m368 (E-851): dispatch against the oracle. Expected: of the methods the oracle says apply, the one more specific
# than each other (`Base.morespecific`, asked pair by pair in the world); none, or no such one: a MethodError. And the static
# parameters the oracle derives. A warm function is called through three phases with an event between them; each call goes
# dynamically (dyn), through a caller compiled at the types (stat), and through one compiled at wide types (wide).
#     dispatch.jl <first seed> <trials>
# A mismatch is printed with what a function never called gives (cold), and tags: `eq` two signatures equal by the
# memberships in some phase (finding 475's rule), `end` a type's membership ended (476), `setj`/`sete` a set joined or left a set.
using TraitWorld, Random
include(joinpath(@__DIR__, "oracle.jl")); using .Oracle; include(joinpath(@__DIR__, "defs.jl"))
ev(s) = Core.eval(Main, Meta.parse(s)); get_(s) = Base.invokelatest(getglobal, Main, Symbol(s)); ty(s) = ev(s)
const cnt = Dict{String,Int}(); inc(k) = (cnt[k] = get(cnt, k, 0) + 1)
value(v) = v[1] == :n ? (v[2] == :Int ? "1" : v[2] == :Float64 ? "1.5" : v[2] == :String ? "\"s\"" : "$(v[2])()") : v[1] == :tup ? "(" * join(value.(v[2:end]), ",") * ",)" :
    v[2] == :Type ? src(v[3][2]) : "$(src(v))()"
hastype(v) = (v[1] == :app && v[2] == :Type) || (v[1] == :tup && any(hastype, v[2:end]))
body(k, s) = " = ($k, " * join(["(@isdefined($(v[1])) ? $(v[1]) : nothing)" for v in s.vars], ", ") * ")"
out(f, a) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? :ME : Symbol(nameof(typeof(e))) end
decl(a, b) = ccall(:jl_subtype_declared, Cint, (Any, Any), a, b) != 0
const WIDE = Any[N(:Any), N(:Any), N(:PP), N(:QQ), N(:RR), N(:AV), N(:Number), U(N(:PP), N(:Int)), U(N(:QQ), N(:Int)), U(N(:PP), N(:QQ)), U(N(:AV), N(:PP)), U(N(:A1), N(:QQ)), U(N(:A2), N(:Int)),
    App(:Vector, Sub(N(:PP))), App(:Type, Sub(N(:PP))), U(App(:Vector, Sub(N(:PP))), N(:QQ))]
function trial(id)
    r = MersenneTwister(id); w = newworld()
    E, J, M, Z = Symbol.(("E", "J", "M", "Z"), id)
    for x in (E, J, M); ev("struct $x end"); end
    ev("@trait $Z"); ev("@implement PP $E"); ev("@implement $Z $M"); w.mem[E] = Set([:PP]); w.mem[M] = Set([Z]); push!(w.sets, Z)
    w.mem[Z] = Set{Symbol}(); rand(r) < 0.5 && (ev("@implement PP $Z"); push!(w.mem[Z], :PP))
    nm = (sets = [:PP, :PP, :QQ, :RR, Z], conc = [CONC; E; J; M], abs = ABS)
    n = rand(r, (1, 1, 2, 2, 3)); ms = Any[]; tags = Set{String}(); hist = String[]; k = 0; shown = 0
    F = "f$id"; ev("function $F end"); for a in (n, n + 1); xs = join(["x$i" for i in 1:a], ","); ev("S$(id)_$a($xs) = $F($xs)"); ev("W$(id)_$a($xs) = $F(" * join(["x$i[]" for i in 1:a], ",") * ")"); end
    function add!()
        s = gensig(r, nm, n); T = Base.invokelatest(ty, sigtype(s)); any(m -> decl(m[3], T) && decl(T, m[3]), ms) && return
        k += 1; push!(ms, (k, s, T)); ev(sigsrc(s; name = F) * body(k, s)); push!(hist, "+$k")
    end
    foreach(_ -> add!(), 1:rand(r, 2:5))
    eqs() = any(i != j && Base.invokelatest(<:, ms[i][3], ms[j][3]) && Base.invokelatest(<:, ms[j][3], ms[i][3]) for i in eachindex(ms), j in eachindex(ms)) && push!(tags, "eq")
    for phase in 1:3
        if phase > 1
            e = rand(r, 1:6)
            if e <= 2; add!()
            elseif e == 3; X = rnd(r, [:PP, :QQ, :RR, Z]); ev("@implement $X $J"); w.mem[J] = union(get(w.mem, J, Set{Symbol}()), [X]); push!(hist, "J in $X")
            elseif e == 4 && !isempty(w.mem[E]); ev("delete_membership(PP, $E)"); empty!(w.mem[E]); push!(hist, "E out of PP"); push!(tags, "end")
            elseif e == 5 && :PP in w.mem[Z]; ev("delete_membership(PP, $Z)"); delete!(w.mem[Z], :PP); push!(hist, "Z out of PP"); push!(tags, "sete")
            elseif e >= 5 && !(:QQ in w.mem[Z]); ev("@implement QQ $Z"); push!(w.mem[Z], :QQ); push!(hist, "Z in QQ"); push!(tags, "setj")
            end
        end
        eqs()
        ord = Dict((a[1], b[1]) => Base.invokelatest(Base.morespecific, a[3], b[3]) for a in ms for b in ms if a[1] != b[1])
        for _ in 1:10
            b = rnd(r, ms); na = b[2].va !== nothing && rand(r) < 0.5 ? n + 1 : n
            vs = argtypes(r, w, nm, b[2], na)
            (any(v -> v[1] == :tup && hastype(v), vs) || count(hastype, vs) > 1) && continue   # (two type values on one variable are `DataType`s)
            ap = [(m, apply_sig(w, m[2], vs)) for m in ms]; ap = [(m, x[2]) for (m, x) in ap if x[1]]
            win = [(m, x) for (m, x) in ap if all(o -> o[1][1] == m[1] || ord[(m[1], o[1][1])], ap)]
            want = isempty(win) ? :ME : win[1][1][1]; isempty(win) && inc(isempty(ap) ? "none" : "ambiguous")
            a = Any[Core.eval(Main, Meta.parse(value(v))) for v in vs]; what = join(src.(v for v in vs), ", ")
            refs = Any[(c = [t for t in WIDE if !isempty(Base.invokelatest(Oracle.cov, w, v, t))]; (t = rnd(r, c); (t, v))) for v in vs]
            way = randperm(r, 3)
            for y in way
                kind = ("dyn", "stat", "wide")[y]
                got = y == 1 ? out(get_(F), a) : y == 2 ? out(get_("S$(id)_$na"), a) :
                    out(get_("W$(id)_$na"), Any[Base.invokelatest(Base.RefValue{Core.eval(Main, Meta.parse(src(t[1])))}, x) for (t, x) in zip(refs, a)])
                inc("calls"); ws = y == 3 ? " (at " * join([src(t[1]) for t in refs], ", ") * ")" : ""
                g = got isa Tuple ? got[1] : got; push!(hist, "$kind($what)=$g")
                bad = g != want; sp = ""
                if !bad && got isa Tuple
                    s, sv = win[1][1][2], win[1][2]
                    for i in eachindex(s.vars); (sv[i] === nothing || hastype(sv[i]) || any(u -> u[2] == V(s.vars[i][1]), s.vars)) && continue
                        x = got[1+i]; x === Base.invokelatest(ty, src(sv[i])) || (bad = true; sp = " $(s.vars[i][1]) = $x, oracle $(src(sv[i]))"); end
                end
                bad || continue
                C = "c$(id)_$(length(hist))"; ev("function $C end"); for m in ms; ev(sigsrc(m[2]; name = C) * body(m[1], m[2])); end
                cold = out(get_(C), a); cold = cold isa Tuple ? cold[1] : cold; inc("bad" * (isempty(sp) ? "" : "SPAR") * (cold == want ? "" : "COLD") * (isempty(tags) ? "" : "_" * join(sort!(collect(tags)), "+")))
                (shown += 1) > 3 && continue
                println("MIS trial $id phase $phase $kind$ws at ($what): got $g, want $want, cold $cold$sp | applies $([x[1][1] for x in ap]) tags [", join(tags, ","), "]\n    ",
                    join(["$(m[1]): " * sigsrc(m[2]) for m in ms], "\n    "), "\n    history: ", join((get(ENV, "FULL", "") == "" ? last(hist, 14) : hist), " "))
            end
        end
    end
    inc("functions")
end
first_line(e) = split(sprint(showerror, e), '\n')[1]
function main(first, count)
    err = 0
    for id in first:first+count-1
        try Base.invokelatest(trial, id) catch e; e isa InterruptException && rethrow(); err += 1; println("ERR trial $id ", first_line(e)); end
        flush(stdout)
    end
    println("dispatch: seeds $first to $(first + count - 1), errors $err ", join(["$k $(cnt[k])" for k in sort!(collect(keys(cnt)))], " "))
end
redirect_stderr(devnull) do; main(parse(Int, ARGS[1]), parse(Int, ARGS[2])); end
