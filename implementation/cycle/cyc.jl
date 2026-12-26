# cyc.jl: random programs whose functions call each other in inference cycles, then changes that end the code of one of them.
#   cyc.jl gen <dir> <seed>      the packages Cy<seed>L (the leaves), Cy<seed>A (the members, called while its image is made), Cy<seed>B (changes of leaves), Cy<seed>D (changes of members, called)
#   cyc.jl session <seed>        the program in a module, then every change, one after another
#   cyc.jl image <seed> <order>  the packages loaded in the order
# The right answer is that of the same definitions evaluated anew, in a module where nothing ran between them.
using Random
struct Prog; defs::Vector{String}; changes::Vector{String}; members::Vector{Symbol}; end
function program(seed)
    R = MersenneTwister(seed); k = rand(R, 2:6); ms = [Symbol(:m, i) for i in 1:k]; nl = rand(R, 1:3)
    defs = ["leaf$j(n) = $j" for j in 1:nl]
    # every member calls the next one, and with some probability another; a member may call a leaf at its end or on its way
    for i in 1:k
        next = ms[mod1(i + 1, k)]; other = rand(R, ms); shape = rand(R, 1:6); l = rand(R, 1:nl); l2 = rand(R, 1:nl)
        arg = rand(R, ["n - 1", "n - 1", "(n::Int) - 1", "Base.inferencebarrier(n - 1)::Int"])
        stop = rand(R, ["leaf$l(n)", "leaf$l(n)", "$i", "string(leaf$l(n))", "Any[leaf$l(n)][1]"])
        rec = rand(R, ["$next($arg)", "$next($arg)", "(x = $next($arg); x isa Int ? x + 1 : x)", "(leaf$l2(n) isa String ? $other($arg) : $next($arg))", "(n > 2 ? $other($arg) : $next($arg))", "(Base.promote_op($next, Int); $next($arg))"])
        no = rand(R, ["", "@noinline "])
        push!(defs, shape == 1 ? "$(no)$(ms[i])(@nospecialize(n)) = n == 0 ? $stop : $rec" : shape == 2 ? "$(no)$(ms[i])(n, r...) = n == 0 ? $stop : $rec" :
                    shape == 3 ? "$(no)$(ms[i])(n; kw = 1) = n == 0 ? $stop : $rec" : shape == 4 ? "$(no)$(ms[i])(n::Integer) = n == 0 ? $stop : $rec" : "$(no)$(ms[i])(n) = n == 0 ? $stop : $rec")
    end
    changes = String[]
    for c in 1:rand(R, 1:4)
        l = rand(R, 1:nl); m = rand(R, ms)
        push!(changes, rand(R, ["leaf$l(n::Int) = \"c$c\"", "leaf$l(n::Int) = \"c$c\"", "leaf$l(n::Integer) = :c$c", "leaf$l(n) = \"r$c\"", "$m(n::Int) = \"m$c\"", "leaf$l(n::String) = $c"]))
    end
    return Prog(defs, changes, ms)
end
const M0 = Main
g(M, n) = Base.invokelatest(getglobal, M, n)
one(f) = try; x = Base.invokelatest(f); string(typeof(x), " ", x); catch e; string("throws ", typeof(e)); end
answers(M, p) = Any[one(() -> g(M, m)(k)) for m in p.members for k in (0, 1, 3, 7)]
types(M, p) = Any[only(Base.return_types(g(M, m), (Int,))) for m in p.members]
fresh(p, n) = (M = Module(:M); Core.eval(M, :(using Base)); foreach(s -> include_string(M, s), [p.defs; p.changes[n]]); M)
function judge(what, M, p, n, seed)
    x = answers(M, p); y = answers(fresh(p, n), p); bad = 0
    for i in eachindex(x); x[i] == y[i] && continue; bad += 1; println("STALE seed $seed $what: ", p.members[cld(i, 4)], "(", (0, 1, 3, 7)[mod1(i, 4)], ") gives ", x[i], ", right ", y[i], "   ", join([p.defs; p.changes[n]], "; ")); end
    # an answer outside what inference says the call returns
    for (i, T) in enumerate(types(M, p)), k in (0, 1, 3, 7); v = try; Base.invokelatest(g(M, p.members[i]), k); catch; continue; end; v isa T || (bad += 1; println("STALE seed $seed $what: ", p.members[i], "($k) isa ", typeof(v), " outside ", T)); end
    return length(x), bad
end
# the changes an image can hold: none that replaces a method; those of the leaves (package B) and those of the members (package D)
function kept(p); seen = Set(first.(split.(p.defs, " = "))); out = Int[]; for (i, c) in enumerate(p.changes); h = first(split(c, " = ")); h in seen || (push!(seen, h); push!(out, i)); end; out; end
leafs(p) = [i for i in kept(p) if startswith(p.changes[i], "leaf")]; membs(p) = [i for i in kept(p) if startswith(p.changes[i], "m")]
if ARGS[1] == "gen"
    dir, seed = ARGS[2], parse(Int, ARGS[3]); p = program(seed); P = "Cy$(seed)"; names_ = join(p.members, ", ")
    run_ = "for m in ($names_,), k in (0, 1, 3, 7); try; m(k); catch; end; end"
    uuid(c) = "00000000-0000-0000-000$c-" * lpad(seed, 12, '0'); L = [d for d in p.defs if startswith(d, "leaf")]; ln = join(("leaf$j" for j in 1:length(L)), ", ")
    ch(is, X) = join((replace(p.changes[i], r"^(leaf\d+|m\d+)" => SubstitutionString("$P$X.\\1")) for i in is), "\n")
    for (n, c, body, deps) in ((1, "L", join(L, "\n"), ()), (2, "A", "using $(P)L: $ln\n" * join([d for d in p.defs if !startswith(d, "leaf")], "\n") * "\n" * run_, ("L" => 1,)), (3, "B", "using $(P)L\n" * ch(leafs(p), "L"), ("L" => 1,)),
            (4, "D", "using $(P)A: $(P)A, $names_\n" * ch(membs(p), "A") * "\n" * run_, ("A" => 2,)))
        mkpath(joinpath(dir, "$P$c", "src")); write(joinpath(dir, "$P$c", "src", "$P$c.jl"), "module $P$c\n$body\nend\n")
        write(joinpath(dir, "$P$c", "Project.toml"), "name = \"$P$c\"\nuuid = \"$(uuid(n))\"\nversion = \"0.1.0\"\n[deps]\n" * join(("$P$d = \"$(uuid(k))\"\n" for (d, k) in deps)))
    end
elseif ARGS[1] == "session"
    seed = parse(Int, ARGS[2]); p = program(seed); M = fresh(p, Int[]); answers(M, p); a = b = 0
    for n in 1:length(p.changes); include_string(M, p.changes[n]); x = judge("after change $n", M, p, 1:n, seed); global a += x[1]; global b += x[2]; end
    println("SEED session $seed asked $a stale $b")
else
    seed = parse(Int, ARGS[2]); p = program(seed); P = "Cy$(seed)"; a = b = 0; on = Int[]; A = nothing
    for c in split(ARGS[3], ","); Core.eval(Main, :(import $(Symbol(P, c)))); c == "B" && append!(on, leafs(p)); c == "D" && append!(on, membs(p)); c in ("A", "D") && (global A = only(m for (k, m) in Base.loaded_modules if k.name == P * "A"))
        A === nothing && continue
        x = judge("order $(ARGS[3]) after $c", A, p, on, seed); global a += x[1]; global b += x[2]; end
    println("SEED image $seed asked $a stale $b")
end
