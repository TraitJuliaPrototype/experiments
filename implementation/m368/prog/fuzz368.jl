# m368 (E-826): warm against cold, for what one method hides of another. `fuzz368.jl <seed> <seconds>`
# Each trial defines a function of two to five methods, most unspecialized, over positions where one signature could cover
# another once a type joins a set, calls it at random arguments, and between three phases adds a method, declares a
# membership or ends one. Each call is made on the warm function and on a fresh one of the same methods. A trial stops
# where two of its methods' signatures are, or were, equal in some phase (finding 475, a rule of its own).
using TraitWorld, MD, Random
const POS = ["Gro", "Nam", "Sbs", "Union{Gro,Int}", "Union{Nam,Int}", "Union{Gro,Nam}", "Union{Sbs,LTE}", "Union{Gro,LTE}", "Union{Nam,LTJ}", "Vector{<:Gro}",
    "Union{Vector{<:Gro},Vector{Int}}", "Union{Vector{S},Gro}", "Type{<:Gro}", "Union{Type{<:Gro},Type{Int}}", "Tuple{Gro}", "Union{Tuple{Gro},Tuple{Int}}", "Tuple", "Tuple{Any}",
    "AV", "Union{AV,Int}", "T", "Vector{T}", "Int", "LTE", "LTJ", "Any", "Any", "Any", "Vector", "DataType", "Union{Int,String}", "Number"]
function mkmethod(rng, id, nargs)
    ps = String[]
    for i in 1:nargs
        t = rand(rng, POS); va = i == nargs && rand(rng) < 0.15 ? "..." : ""
        push!(ps, rand(rng) < 0.65 ? "@nospecialize(x$i::$t$va)" : "x$i::$t$va")
    end
    s = join(ps, ", "); wh = String[]
    occursin(r"\bT\b", s) && push!(wh, rand(rng, ["T<:Gro", "T<:Union{Gro,Int}", "T<:Nam", "T<:Union{Gro,LTE}"])); occursin(r"\bS\b", s) && push!(wh, "S")
    "FNAME($s)" * (isempty(wh) ? "" : " where {" * join(wh, ", ") * "}") * " = $id"
end
out(f, a) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? "MethodError" : string(nameof(typeof(e))) end
define(name, ms) = for m in ms; Core.eval(Main, Meta.parse(replace(m, "FNAME" => name))); end
get_(s) = Base.invokelatest(getglobal, Main, Symbol(s))
equal_sigs(f) = (ss = [Tuple{Base.unwrap_unionall(m.sig).parameters[2:end]...} for m in Base.invokelatest(methods, f)]; ws = [m.sig for m in Base.invokelatest(methods, f)];
    any(i != j && Base.invokelatest(<:, ws[i], ws[j]) && Base.invokelatest(<:, ws[j], ws[i]) for i in eachindex(ws), j in eachindex(ws)))
function main(seed, secs)
    rng = MersenneTwister(seed); t0 = time(); t = 0; ncalls = 0; bad = 0; amb = 0; stopped = 0; bads = 0
    while time() - t0 < secs
        t += 1; id = 1000seed + t
        E = Symbol(:LTE, id); J = Symbol(:LTJ, id); Core.eval(Main, :(struct $E end)); Core.eval(Main, :(struct $J end)); Core.eval(Main, :(@implement Gro $E))
        le, lj = Base.invokelatest(get_(E)), Base.invokelatest(get_(J)); sub(m) = replace(m, r"\bLTE\b" => string(E), r"\bLTJ\b" => string(J))
        nargs = rand(rng, 1:2); ms = [sub(mkmethod(rng, k, nargs)) for k in 1:rand(rng, 2:5)]
        g() = rand(rng, Any[GW(1), NV(), BV(), SV(), AM(), AN(), le, lj, 1, "s", 1.5, nothing])
        one() = (r = rand(rng); r < 0.7 ? g() : r < 0.8 ? (v = g(); [v]) : r < 0.9 ? typeof(g()) : (g(),))
        warm = "w$id"; define(warm, ms); fw = get_(warm); hist = String[]; wrong = false
        length(Base.invokelatest(methods, fw)) == length(unique(ms)) || (stopped += 1; continue)   # (one replaced another)
        for phase in 1:3
            if phase > 1
                e = rand(rng, 1:4)
                if e == 1; m = sub(mkmethod(rng, 40 + phase, nargs)); push!(ms, m); define(warm, [m]); push!(hist, m)
                elseif e == 2; Core.eval(Main, :(@implement $(rand(rng, [:Gro, :Nam])) $J)); push!(hist, "join")
                elseif e == 3 && !("end" in hist); Core.eval(Main, :(delete_membership(Gro, $E))); push!(hist, "end"); end
            end
            probe = "p$(id)_$phase"; define(probe, ms)
            if length(Base.invokelatest(methods, get_(probe))) != length(Base.invokelatest(methods, fw)) || equal_sigs(get_(probe)); stopped += 1; break; end
            for j in 1:8
                a = Any[one() for _ in 1:nargs]; r = out(fw, a); cold = "c$(id)_$(phase)_$j"; define(cold, ms); rc = out(get_(cold), a); ncalls += 1; amb += rc == "MethodError"
                push!(hist, "(" * join(string.(typeof.(a)), ", ") * ")=$r")
                if r != rc
                    bad += 1; wrong = true
                    bad <= 5 && println("fuzz368: MISMATCH seed $seed trial $t phase $phase: warm $r, cold $rc at (", join(string.(typeof.(a)), ", "), ")\n    ", join(ms, "\n    "), "\n    history: ", join(hist, " "))
                end
            end
        end
        bads += wrong
    end
    println("fuzz368: seed $seed: $t functions ($stopped with equal signatures), $ncalls calls, $amb MethodErrors, mismatches $bad in $bads functions")
end
redirect_stderr(devnull) do; main(parse(Int, ARGS[1]), parse(Float64, ARGS[2])); end
