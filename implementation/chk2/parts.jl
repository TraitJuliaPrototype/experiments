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
    c("base/$n/wrong", :refuse, b * "function g($as)::$rt$w\nreturn $e\nend", ("g($x)" for x in cl)...)
    c("base/$n/narrowed", :pass, b * "function g($as)::$rt$w\ny = $v\nreturn y === nothing ? $alt : $(v == "p.a" ? "x * y" : replace(e, Regex("\\b$v\\b") => "y"))\nend", ("g($x)" for x in cl)...)
end
# --- what `findfirst` gives
c("find/vec/wrong", :refuse, "export g\nfunction g(v::Vector{Int})::Int\nreturn v[findfirst(x -> x > 1, v)]\nend", "g([2])", "g([1])")
c("find/vecT/wrong", :refuse, "export g\nfunction g(v::Vector{T}, k::T)::T where {T}\nreturn v[findfirst(x -> isequal(x, k), v)]\nend", "g([2], 2)", "g([1], 2)")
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
