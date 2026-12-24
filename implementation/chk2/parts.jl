# finding 674: every part of an argument's type is settled, by the contract or by a method that covers it. Generated twins, `<receiver>/<callee>/<argument>/<form>`:
# a callee (of the module's own trait, another package's, Base's; a declared function; a `Callable`; a constructor; Base's own at concrete types) that takes a part
# of an argument's type, wrong as it is, and right where the argument is narrowed first or the callee takes each part.
TRB = "op(x::Tr, n::Int)::Int\nob(x::Tr, n::Union{Int, String})::Int\nop1(x::Tr)::Int\n"
IMB(T) = "@implement Tr $T begin\nop(x, n) = n\nob(x, n) = 1\nop1(x) = 1\nend\n"
TR = "@trait Tr begin\n$(TRB)end\n" * IMB("Int64") * IMB("String")
FN = "f2(x::Tr, n::Int)::Int = n\nf3(x::Tr, n::Int)::Int = n\nf3(x::Tr, n::String)::Int = 2\n"
OWN = TR * FN * "export Tr, op, ob, op1\n"
DEP = "export Tr, op, ob, op1, f2, f3\n" * TR * FN
# --- the receivers: name => (the argument, its value in the body, what a call gives it, the text before `g`)
RCV = ["openT" => ("x::T", "x", " where {T <: Tr}", "1", ""), "trait" => ("x::Tr", "x", "", "1", ""), "box" => ("x::Dynamic{Tr}", "x", "", "Dynamic{Tr}(1)", ""),
       "elem" => ("v::Vector{Tr}", "v[1]", "", "Tr[1]", ""), "elemT" => ("v::Vector{T}", "v[1]", " where {T <: Tr}", "[1]", ""), "conc" => ("x::Int", "x", "", "1", ""),
       "field" => ("s::Hold", "s.x", "", "Hold(1)", "struct Hold; x::Tr; end\nexport Hold\n")]
# --- the arguments: name => (the argument, the value in the body, a right call's, a wrong one's, the test that narrows, the part taken)
ARG = ["string" => ("r::Union{Int, String}", "r", "1", "\"a\"", "r isa Int"), "nothing" => ("r::Union{Int, Nothing}", "r", "1", "nothing", "r !== nothing"),
       "missing" => ("r::Union{Int, Missing}", "r", "1", "missing", "r !== missing"),
       "any" => ("r::Any", "r", "1", "\"a\"", "r isa Int"), "elem" => ("r::Vector{Union{Int, Nothing}}", "r[1]", "Union{Int, Nothing}[1]", "Union{Int, Nothing}[nothing]", "r[1] isa Int")]
for (rn, (ra, rv, w, rc, pre)) in RCV, (an, (aa, av, ok, no, test)) in ARG, (dn, dep) in ("own" => "", "dep" => DEP)
    b = (dep == "" ? OWN : "") * pre * "export g\n"
    G(body, a = aa) = b * "function g($ra, $a)::Int$w\n$body\nend"
    cl = ("g($rc, $ok)", "g($rc, $no)")
    for (cn, f) in ("op" => "op", "fn" => "f2")
        c("$rn/$dn-$cn/$an/wrong", :refuse, G("return $f($rv, $av)"), cl...; dep)
        an == "elem" || c("$rn/$dn-$cn/$an/narrowed", :pass, G("return $test ? $f($rv, $av) : 0"), cl...; dep)
        c("$rn/$dn-$cn/$an/bound", :pass, G("y = $av\nreturn y isa Int ? $f($rv, y) : 0"), cl...; dep)
    end
    an == "string" && for (cn, f) in ("op" => "ob", "fn" => "f3")
        c("$rn/$dn-$cn/$an/both", :pass, G("return $f($rv, $av)"), cl...; dep)
    end
    an in ("string", "nothing") && dn == "own" && for (kn, sep) in ("optional" => ", ", "keyword" => "; ")
        k = kn == "optional" ? "$aa = $no" : "$aa = $no"
        hd(body) = b * "function g($ra$sep$k)::Int$w\n$body\nend"
        q = kn == "optional" ? ("g($rc)", "g($rc, $ok)") : ("g($rc)", "g($rc; r = $ok)")
        c("$rn/$dn-op/$an/$kn-wrong", :refuse, hd("return op($rv, r)"), q...; dep)
        c("$rn/$dn-op/$an/$kn-narrowed", :pass, hd("return $test ? op($rv, r) : 0"), q...; dep)
    end
end
# --- the first argument itself a union: a member of the trait or not
for (dn, dep) in ("own" => "", "dep" => DEP), (tn, T, w, no) in (("T", "T", " where {T <: Tr}", "nothing"), ("Tr", "Tr", "", "nothing"), ("Int", "Int", "", "nothing"))
    b = (dep == "" ? OWN : "") * "export g\n"
    for f in ("op", "f2")
        c("first-$tn/$dn-$f/wrong", :refuse, b * "function g(x::Union{$T, Nothing})::Int$w\nreturn $f(x, 1)\nend", "g(1)", "g(nothing)"; dep)
        c("first-$tn/$dn-$f/narrowed", :pass, b * "function g(x::Union{$T, Nothing})::Int$w\nreturn x === nothing ? 0 : $f(x, 1)\nend", "g(1)", "g(nothing)"; dep)
    end
end
# --- Base's traits, as ordinary code meets them
BC = [("index-T", "v::V, i::Union{Int, Nothing}", " where {V <: Indexable}", "(v[i]; nothing)", "Nothing", ("[1], 1", "[1], nothing"), "i"),
      ("index-tr", "v::Indexable, i::Union{Int, Nothing}", "", "(v[i]; nothing)", "Nothing", ("[1], 1", "[1], nothing"), "i"),
      ("index-vec", "v::Vector{Int}, i::Union{Int, Nothing}", "", "v[i]", "Int", ("[1], 1", "[1], nothing"), "i"),
      ("index-vecT", "v::Vector{T}, i::Union{Int, Nothing}", " where {T}", "v[i]", "T", ("[1], 1", "[1], nothing"), "i"),
      ("add-T", "x::T, r::Union{T, Nothing}", " where {T <: FloatLike}", "x + r", "T", ("1.0, 1.0", "1.0, nothing"), "r"),
      ("mul-field", "p::P{T}, x::T", " where {T <: FloatLike}", "x * p.a", "T", ("P(1.0, 1.0), 1.0", "P(nothing, 1.0), 1.0"), "p.a"),
      ("add-tr", "x::FloatLike, r::Union{Float64, Nothing}", "", "(x + r; nothing)", "Nothing", ("1.0, 1.0", "1.0, nothing"), "r"),
      ("less-T", "x::T, r::Union{T, Nothing}", " where {T <: Comparable}", "isless(x, r)", "Bool", ("1.0, 1.0", "1.0, nothing"), "r"),
      ("add-int", "x::Int, r::Union{Int, Nothing}", "", "x + r", "Int", ("1, 1", "1, nothing"), "r"),
      ("length", "r::Union{String, Nothing}", "", "length(r)", "Int", ("\"a\"", "nothing"), "r"),
      ("lengthT", "r::Union{Vector{T}, Nothing}", " where {T}", "length(r)", "Int", ("[1]", "nothing"), "r"),
      ("iterate", "r::Union{Vector{T}, Nothing}", " where {T}", "iterate(r) === nothing ? 1 : 2", "Int", ("[1]", "nothing"), "r"),
      ("unary", "x::Union{T, Nothing}", " where {T <: FloatLike}", "-x", "T", ("1.0", "nothing"), "x")]
PS = "struct P{T <: FloatLike}; a::Union{T, Nothing}; P(a::Union{T, Nothing}, x::T) where {T <: FloatLike} = new{T}(a); end\nexport P\n"
for (n, as, w, e, rt, cl, v) in BC
    alt = rt == "T" ? (occursin("Vector{T}", as) ? "v[1]" : occursin("x::T,", as) || occursin("x::T", as) ? "x" : "one(T)") : rt == "Bool" ? "false" : rt == "Nothing" ? "nothing" : "0"
    n == "unary" && (alt = "zero(T)")
    b = (n == "mul-field" ? PS : "") * "export g\n"
    # (Base's own `v[nothing]` at an array takes every index and raises an ArgumentError on purpose: no part is without a method)
    c("base/$n/wrong", n in ("index-vec", "index-vecT") ? :any : :refuse, b * "function g($as)::$rt$w\nreturn $e\nend", ("g($x)" for x in cl)...)
    # (a box and a `Float64` have no `+`; `T` of `x::Union{T, Nothing}` has no value at `nothing`)
    c("base/$n/narrowed", n in ("add-tr", "unary") ? :any : :pass, b * "function g($as)::$rt$w\ny = $v\nreturn y === nothing ? $alt : $(v == "p.a" ? "x * y" : replace(e, Regex("\\b$v\\b") => "y"))\nend", ("g($x)" for x in cl)...)
end
# --- what `findfirst` gives
c("find/vec/wrong", :any, "export g\nfunction g(v::Vector{Int})::Int\nreturn v[findfirst(x -> x > 1, v)]\nend", "g([2])", "g([1])")
c("find/vecT/wrong", :any, "export g\nfunction g(v::Vector{T}, k::T)::T where {T}\nreturn v[findfirst(x -> isequal(x, k), v)]\nend", "g([2], 2)", "g([1], 2)")
c("find/vecT/narrowed", :pass, "export g\nfunction g(v::Vector{T}, k::T)::T where {T}\ni = findfirst(x -> isequal(x, k), v)\nreturn i === nothing ? k : v[i]\nend", "g([2], 2)", "g([1], 2)")
c("find/index/wrong", :refuse, "export g\nfunction g(v::V, w::Vector{Int})::Nothing where {V <: Indexable}\nv[findfirst(x -> x > 1, w)]\nreturn nothing\nend", "g([1], [2])", "g([1], [1])")
# --- a `Callable`, a constructor, a vararg
for (an, (aa, av, ok, no, test)) in ARG, (cn, cb) in ("callable" => "Callable{Tuple{Int}, Int}", "all" => "All{Function, Callable{Tuple{Int}, Int}}")
    c("$cn/$an/wrong", :refuse, "export g\nfunction g(f::$cb, $aa)::Int\nreturn f($av)\nend", "g(x -> 1, $ok)", "g(x -> x + 1, $no)")
    c("$cn/$an/bound", :pass, "export g\nfunction g(f::$cb, $aa)::Int\ny = $av\nreturn y isa Int ? f(y) : 0\nend", "g(x -> 1, $ok)", "g(x -> x + 1, $no)")
end
CT = "struct Ct; x::Int; Ct(x::Int) = new(x); end\nstruct Cv{T}; x::T; y::Int; Cv(x::T, y::Int) where {T} = new{T}(x, y); end\nexport Ct, Cv, g\n"
for (an, (aa, av, ok, no, test)) in ARG
    c("ctor/$an/wrong", :refuse, CT * "function g($aa)::Int\nreturn Ct($av).x\nend", "g($ok)", "g($no)")
    c("ctor/$an/bound", :pass, CT * "function g($aa)::Int\ny = $av\nreturn y isa Int ? Ct(y).x : 0\nend", "g($ok)", "g($no)")
    c("ctorT/$an/wrong", :refuse, CT * "function g(x::T, $aa)::Int where {T}\nreturn Cv(x, $av).y\nend", "g(1, $ok)", "g(1, $no)")
    c("ctorT/$an/bound", :pass, CT * "function g(x::T, $aa)::Int where {T}\ny = $av\nreturn y isa Int ? Cv(x, y).y : 0\nend", "g(1, $ok)", "g(1, $no)")
end
VA = OWN * "va(x::Tr, ns::Int...)::Int = length(ns)\nexport g, va\n"
for (n, a, cs, want) in (("wrong", "va(x, r, 1)", ("g(1, 1)", "g(1, nothing)"), :refuse), ("narrowed", "r === nothing ? 0 : va(x, r, 1)", ("g(1, 1)", "g(1, nothing)"), :pass)), (tn, T, w) in (("T", "T", " where {T <: Tr}"), ("Tr", "Tr", ""))
    c("vararg-$tn/$n", want, VA * "function g(x::$T, r::Union{Int, Nothing})::Int$w\nreturn $a\nend", cs...)
end
# --- a trait with an operation of two of its members (its variable is read at a stand-in, no box)
TS(T) = "@implement Ts $T begin\nsm(x, y) = true\nsp(x, n) = n\nst(x, y) = 1\nend\n"
TSS = "@trait Ts begin\nsm(x::Ts, y::Self)::Bool\nsp(x::Ts, n::Int)::Int\nst(x::Ts, y::Union{Self, Nothing})::Int\nend\n" * TS("Int64") * TS("String") *
      "f2(x::T, n::Int)::Int where {T <: Ts} = n\nf3(x::T, n::Int)::Int where {T <: Ts} = n\nf3(x::T, n::String)::Int where {T <: Ts} = 2\nf4(x::T, y::T)::Int where {T <: Ts} = 4\n"
for (dn, dep) in ("own" => "", "dep" => "export Ts, sm, sp, st, f2, f3, f4\n" * TSS)
    b = (dep == "" ? TSS * "export Ts, sm, sp, st\n" : "") * "export g\n"
    for (n, want, a, e, cs) in (("sp-string", :refuse, "x::T, r::Union{Int, String}", "sp(x, r)", ("g(1, 1)", "g(1, \"a\")")), ("sp-nothing", :refuse, "x::T, r::Union{Int, Nothing}", "sp(x, r)", ("g(1, 1)", "g(1, nothing)")),
            ("sm-nothing", :refuse, "x::T, r::Union{T, Nothing}", "sm(x, r) ? 1 : 0", ("g(1, 1)", "g(1, nothing)")), ("sm-narrowed", :pass, "x::T, r::Union{T, Nothing}", "r === nothing ? 0 : sm(x, r) ? 1 : 0", ("g(1, 1)", "g(1, nothing)")),
            ("st-nothing", :pass, "x::T, r::Union{T, Nothing}", "st(x, r)", ("g(1, 1)", "g(1, nothing)")), ("sm-other", :refuse, "x::T, r::Int", "sm(x, r) ? 1 : 0", ("g(1, 1)", "g(\"a\", 1)")),
            ("f2-string", :refuse, "x::T, r::Union{Int, String}", "f2(x, r)", ("g(1, 1)", "g(1, \"a\")")), ("f3-both", :pass, "x::T, r::Union{Int, String}", "f3(x, r)", ("g(1, 1)", "g(1, \"a\")")),
            ("f3-missing", :refuse, "x::T, r::Union{Int, String, Missing}", "f3(x, r)", ("g(1, 1)", "g(1, missing)")), ("f4-nothing", :refuse, "x::T, r::Union{T, Nothing}", "f4(x, r)", ("g(1, 1)", "g(1, nothing)")),
            ("f4-narrowed", :pass, "x::T, r::Union{T, Nothing}", "r === nothing ? 0 : f4(x, r)", ("g(1, 1)", "g(1, nothing)")), ("first-nothing", :refuse, "x::Union{T, Nothing}, r::T", "sp(x, 1)", ("g(1, 1)", "g(nothing, 1)")),
            ("vec", :refuse, "v::Vector{Union{T, Nothing}}, r::T", "sm(r, v[1]) ? 1 : 0", ("g(Union{Int, Nothing}[1], 1)", "g(Union{Int, Nothing}[nothing], 1)")),
            ("find", :refuse, "v::Vector{T}, r::T", "sp(r, findfirst(x -> sm(x, r), v))", ("g([1], 1)", "g(Int[], 1)")), ("two-splits", :pass, "r::Union{Int, String}, x::T, y::Union{Int, String}", "f3(x, r) + f3(x, y)", ("g(1, 1, 1)", "g(\"a\", 1, \"b\")")))
        c("self/$dn-$n", want, b * "function g($a)::Int where {T <: Ts}\nreturn $e\nend", cs...; dep)
    end
end
# --- one concrete argument beside one known by its trait; a keyword of the callee's; a callee with a default
KWD = TR * "kf(x::Tr; n::Int = 1)::Int = n\ndf(x::Tr, n::Int = 1)::Int = n\n"
for (dn, dep) in ("own" => "", "dep" => "export Tr, op, ob, op1, kf, df\n" * KWD), (tn, T, w) in (("T", "T", " where {T <: Tr}"), ("Tr", "Tr", ""), ("Int", "Int", ""))
    b = (dep == "" ? KWD * "export Tr, op, ob, op1\n" : "") * "export g\n"
    for (n, want, e) in (("kw", :refuse, "kf(x; n = r)"), ("kw-narrowed", :pass, "r === nothing ? kf(x) : kf(x; n = r)"), ("default", :refuse, "df(x, r)"), ("default-narrowed", :pass, "r === nothing ? df(x) : df(x, r)"))
        c("callee/$dn-$tn-$n", want, b * "function g(x::$T, r::Union{Int, Nothing})::Int$w\nreturn $e\nend", "g(1, 1)", "g(1, nothing)"; dep)
    end
end
# --- 702: a trait whose box forwards nothing (`ConvertsTo{Float64}`), at an open type: its contract's result, and the code after it read
CV(body, res = "Float64") = "export g\nfunction g(x::X)::$res where {X <: ConvertsTo{Float64}}\nreturn $body\nend"
c("conv/right", :pass, CV("convert(Float64, x) * 2"), "g(Int32(1)) == 2.0 || nosuch()")
c("conv/after", :refuse, CV("convert(Float64, x) * \"a\""), "g(Int32(1))")
c("conv/other", :refuse, CV("convert(Int, x)", "Int"), "g(1.5)")
c("conv/result", :pass, CV("convert(Float64, x)", "Int"), "g(Int32(1)) == 1 || nosuch()")      # (the result is converted as any)
c("conv/box", :refuse, "export g\ng(x::Dynamic{ConvertsTo{Float64}})::Float64 = convert(Float64, x)", "g(Dynamic{ConvertsTo{Float64}}(1))")
c("same/two-traits", :refuse, "export g\ng(x::Bounded, a::Dynamic{All{IntegerLike, Bounded}}) = typemax(x) - a", "g(Int8(1), Dynamic{All{IntegerLike, Bounded}}(2))")
