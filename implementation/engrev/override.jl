# engrev: a passed package A (one template of gen.jl), and a passed package B that adds a method of its own, at its own type, to a function
# that A's code calls at the open type, with another result. If B passes too: does A's entry still do what it declares?
#     julia override.jl <shard> <of>
const ARGS2 = copy(ARGS); empty!(ARGS); append!(ARGS, ["1", "0"]); include(joinpath(@__DIR__, "gen.jl"))
const SH, OF = parse.(Int, ARGS2[1:2])
# `sigs <file>`: only write the calls that A's check asks, at P9 (engine on); `with <file>`: take them from there (the present check, which keeps no list)
worst(r) = (ss = [e.state for e in r.entries]; :unbacked in ss ? "C ahead: unbacked" : "C ahead: builds")
const MODE, SF = length(ARGS2) > 2 ? (ARGS2[3], ARGS2[4]) : ("", "")
# `ahead <any>`: only the holes of logs/override-on again, with what `check_fully_typed` says of C's build
const HOLES = Set{String}(); norm(w) = replace(w, r"A\d+" => "A", r"B\d+_\d+_\d+" => "B")
MODE == "ahead" && for f in readdir(joinpath(@__DIR__, "logs/override-on"); join = true), l in eachline(f); a = split(l, '\t'); length(a) > 6 && a[4] in ("WRONG", "NOBUILD") && a[7] == "C passes" && push!(HOLES, norm(join(a[[1, 2, 3, 5]], '|'))); end
const GIVEN = Dict{Int,Vector{Tuple{Int,String}}}(); MODE == "with" && for l in eachline(SF); a = split(l, '\t'); push!(get!(Vector{Tuple{Int,String}}, GIVEN, parse(Int, a[1])), (parse(Int, a[2]), a[3])); end
const LF = Dict(:T => "x", :VT => "v", :I => "i", :F => "0.5", :S => "s", :B => "(i > 1)", :UT => "u", :VI => "w", :DT => "d", :DI => "di", :CT => "c", :PT => "(x, i)", :FT => "f")
fill_(s) = replace(s, r"\{([A-Zifvs]+)\}" => m -> (k = m[2:end-1]; get(LF, Symbol(k), k)))
rows = Any[]
for t in sort(collect(keys(G))), (g, s) in G[t], b in (:none, :Equatable, :Comparable, :FloatLike, :Arithmetic, :Tr)
    g(b) || continue; b === :none || !g(:none) || continue; push!(rows, (t, s, b))
end
const FN = Ref{Any}(); const SIG = Ref{Any}(); const WR = Ref{Any}(); const WV = Ref{Any}()
sub(t, P) = t isa Union ? Union{sub(t.a, P), sub(t.b, P)} : t isa DataType ? (TW.is_standin(t) ? P : t.name.name === :Dynamic && t.parameters[1] isa Type ? (occursin("Tr", string(t.parameters[1])) || TW._istrait_type(t.parameters[1]) ? P : t) :
    isempty(t.parameters) ? t : t.name === Tuple.name ? Tuple{Any[sub(p, P) for p in t.parameters]...} : t.name.wrapper{Any[p isa Type ? sub(p, P) : p for p in t.parameters]...}) : t isa Core.TypeofVararg ? Vararg{sub(t.T, P)} : t
subs(P) = Any[sub(p, P) for p in Base.unwrap_unionall(SIG[]).parameters[2:end]]
const PTEXT = """
struct P9; a::Float64; end
Base.:(==)(p::P9, q::P9)::Bool = p.a == q.a
Base.hash(p::P9, h::UInt)::UInt = hash(p.a, h)
Base.isless(p::P9, q::P9)::Bool = p.a < q.a
Base.:(<)(p::P9, q::P9)::Bool = p.a < q.a
@implement Base.Equatable P9
@implement Comparable P9
"""
const ATEXT = """
Base.:(+)(p::P9, q::P9)::P9 = P9(p.a + q.a)
Base.:(-)(p::P9, q::P9)::P9 = P9(p.a - q.a)
Base.:(-)(p::P9)::P9 = P9(-p.a)
Base.:(*)(p::P9, q::P9)::P9 = P9(p.a * q.a)
Base.zero(::Type{P9})::P9 = P9(0.0)
Base.zero(::P9)::P9 = P9(0.0)
Base.one(::Type{P9})::P9 = P9(1.0)
Base.one(::P9)::P9 = P9(1.0)
Base.convert(::Type{P9}, i::Int)::P9 = P9(Float64(i))
@implement Arithmetic P9
"""
for (k, (t, s, b)) in enumerate(rows)
    k % OF == SH || continue
    names = ["x", "y", "v", "i", "s", "u", "d", "di", "c", "f", "w"]; args = [:T, :T, :VT, :I, :S, :UT, :DT, :DI, :CT, :FT, :VI]
    body = fill_(s); used = [occursin(Regex("\\b$n\\b"), body) for n in names]; used[1] = true
    w = b === :none ? "T" : string("T<:", b === :Equatable ? "Base.Equatable" : b)
    text = string(MODE == "with" && !occursin("rebox", body) ? "export Tr, op1, op2, op3, Box1, unbox, tag, g\n" : "export Tr, op1, op2, op3, Box1, unbox, tag, rebox, g\n", replace(LIBHEAD, "unbox(b::Box1{T})::T where {T} = b.v\n" => ""), MODE == "with" && !occursin("rebox", body) ? first(split(LIBHEAD2, "function rebox")) : LIBHEAD2, "function g(", join([n * "::" * JT[a] for (n, a, q) in zip(names, args, used) if q], ", "), ")::", JT[t], " where {$w}\n    return ", body, "\nend\n")
    b === :FloatLike && continue
    ra = load(Main, "A$k", "@enforce_fully_typed @trait_module\n" * text)
    if !isempty(ra); MODE == "with" && haskey(GIVEN, k) && println(join((t, b, body, "A refused", k, short(ra, 300)), '\t')); continue; end
    A = Base.invokelatest(getglobal, Main, Symbol("A$k"))
    sigs = Any[]
    if MODE == "with"; append!(sigs, get(GIVEN, k, [])); else
    rep = Base.invokelatest(check_bounds, A)
    for v in rep.verdicts, c in v.record
        v.method.name in (:g, :unbox, :rebox) && c.kind !== :store || continue      # (a field's conversion is asked beside the store)
        u = Base.unwrap_unionall(c.sig); u isa DataType || continue
        F = u.parameters[1]; F isa DataType && isdefined(F, :instance) && F <: Function && !(F.instance isa Core.Builtin) && F.name.module !== A || continue
        TW.Bounds.CC.has_standin(c.sig) || occursin("Dynamic", string(c.sig)) || continue
        any(x -> x == c.sig, sigs) || push!(sigs, c.sig)
    end
    end
    if MODE == "sigs"
        P9T = isdefined(Main, :P9) ? Main.P9 : Core.eval(Main, :(struct P9; a::Float64; end; P9))
        for (j, sg) in enumerate(sigs); FN[] = Base.unwrap_unionall(sg).parameters[1]; SIG[] = sg; println(k, '\t', j, '\t', join([replace(string(p), "Main.P9" => "P9") for p in Any[FN[]; subs(P9T)]], ";;")); end
        flush(stdout); continue
    end
    al = Dict(:T => "P9(1.0)", :VT => "P9[P9(1.0), P9(3.0)]", :I => "2", :S => "\"s\"", :UT => "P9(1.0)", :DT => "Dict{P9,Int}(P9(1.0) => 1)", :DI => "Dict{Int,P9}(2 => P9(1.0))", :CT => "Box1{P9}(P9(1.0), 1)", :FT => "(z -> 1)", :VI => "[1, 2]")
    call = [(; f = "g", T = "P9", ret = t, args = [al[a] for (a, q) in zip(args, used) if q])]
    mem = PTEXT * (b === :Arithmetic ? ATEXT : "") * "op1(p::P9)::Int = 1\nop2(p::P9)::P9 = P9(p.a + 1)\n@implement Tr P9\n"
    for (j, sg) in enumerate(sigs), (q, (T1, v1)) in enumerate(((String, "zz"), (Any, true), (Any, "s")))
        MODE == "ahead" && !(norm(join((t, b, body, string(T1, " ", short(sg, 200))), '|')) in HOLES) && continue
        MODE == "with" || (FN[] = Base.unwrap_unionall(sg).parameters[1]; SIG[] = sg); WR[] = T1; WV[] = v1
        jj = MODE == "with" ? sg[1] : j; n = "B$(k)_$(jj)_$q"
        ps = MODE == "with" ? split(sg[2], ";;") : []
        ov = MODE == "with" ? "function (::$(ps[1]))(" * join(["a$i::$p" for (i, p) in enumerate(ps[2:end])], ", ") * ")" * (T1 === Any ? "; return WX[$q]; end\n" : "::String; return \"zz\"; end\n") : "@eval function (::\$(Main.FN[]))(\$([:(\$(Symbol(\"a\", i))::\$t) for (i, t) in enumerate(Main.subs(P9))]...))" * (T1 === Any ? "; return WX[" * string(q) * "]; end\n" : "::\$(Main.WR[]); return \$(Main.WV[]); end\n")
        T1 === Any && (ov = "const WX = Any[1, true, \"s\", 2.0]\n" * ov)
        r = load(Main, n, "@enforce_fully_typed @trait_module\nusing ..A$k\nimport ..A$k: op1, op2, op3\nexport P9\n" * replace(mem, "@implement Base.Eq" => ov * "@implement Base.Eq"))
        what = string(T1, " ", short(MODE == "with" ? sg[2] : sg, 200), " #$k/$jj/$q")
        if !isempty(r); println(join((t, b, body, "B refused", what, short(r, 160)), '\t')); continue; end
        P = Module(Symbol("P$(k)_$(jj)_$q")); Core.eval(P, :(using TraitWorld)); Base.invokelatest(Core.eval, P, Meta.parse("using Main.A$k, Main.$n"))
        bad, nob, out = Base.invokelatest(runcalls, P, call)
        # the second net, as B's precompile asks it where B depends on A; and a passed package C that calls A at B's type
        net = isdefined(TW, :check_added_behaviour) ? Base.invokelatest(TW.check_added_behaviour, Base.invokelatest(getglobal, Main, Symbol(n))) : []      # (none since stage noread)
        ats = Dict(:T => "P9", (k2 => replace(v2, r"\bT\b" => "P9") for (k2, v2) in JT)...)
        pr = [string(nm, "::", ats[a]) for (nm, a, z) in zip(names, args, used) if z]
        rc = load(Main, "C$(k)_$(jj)_$q", "@enforce_fully_typed @trait_module\nusing ..A$k, ..$n\nexport h\nfunction h($(join(pr, ", ")))::$(ats[t])\n    return g($(join([nm for (nm, z) in zip(names, used) if z], ", ")))\nend\n")
        println(join((t, b, body, bad > 0 ? "WRONG" : nob > 0 ? "NOBUILD" : "ok", what, isempty(net) ? "net silent" : "net refuses", isempty(rc) ? "C passes" : "C refused", !isempty(rc) || !ENG ? "" : string(worst(Base.invokelatest(check_fully_typed, Base.invokelatest(getglobal, Main, Symbol("C$(k)_$(jj)_$q"))))), short(join(out, " ;; "), 500), short(rc, 300)), '\t')); flush(stdout)
    end
end
