# the number of arguments: ways to tell a length apart (W), times ways to write an open length (F). The truth of a case is what running it
# at 0, 1, 2 and 4 elements does. harness: lengths.jl itself.   julia --project=<TraitWorld> lengths.jl [part of a name]
using TraitWorld
# a form: its entry's signature, the expression of its elements as a tuple `t`, its call at given elements (Ints), the module's own lines
const F = Any[
 ("va", "a::Int...", "a", xs -> "e($(join(xs, ", ")))", ""),
 ("vaN", "a::Vararg{Int,N}", "a", xs -> "e($(join(xs, ", ")))", "N"),
 ("tuple", "a::Tuple{Vararg{Int}}", "a", xs -> "e(($(join(xs, ", "))$(isempty(xs) ? "" : ",")))", ""),
 ("ntuple", "a::NTuple{N,Int}", "a", xs -> "e(($(join(xs, ", "))$(isempty(xs) ? "" : ",")))", "N"),
 ("T", "a::T", "a", xs -> "e(($(join(xs, ", "))$(isempty(xs) ? "" : ",")))", "T<:Tuple{Vararg{Int}}"),
 ("vec", "v::Vector{NTuple{N,Int}}", "v[1]", xs -> "e([($(join(xs, ", "))$(isempty(xs) ? "" : ","))])", "N"),
 ("struct", "x::S{N}", "x.t", xs -> "e(M.S(($(join(xs, ", "))$(isempty(xs) ? "" : ","))))", "N"),
 ("kwva", "a::Int...; k::Int = 1", "a", xs -> "e($(join(xs, ", ")); k = 2)", ""),
 ("open", "a...", "a", xs -> "e($(join(xs, ", ")))", ""),
]
const BAD = "push!(Int[], \"x\")[1]"
# a way: (name, the module's own lines, the body at the tuple `t`), right at some lengths or at all
const W = Any[
 ("length", "", "length(t) > 1 ? $BAD : 1"), ("length-ok", "", "length(t) > 1 ? 2 : 1"),
 ("cat", "", "length((1, t...)) > 2 ? $BAD : 1"), ("cat-ok", "", "length((1, t...))"),
 ("zeros", "tot(x::Vector{Float64}) = length(x)", "tot(zeros(t...))"), ("zeros-ok", "tot(x::Array{Float64}) = length(x)", "t isa Tuple{Vararg{Int}} ? 1 : 2"),
 ("fill", "tot(x::Vector{Int}) = length(x)", "tot(fill(1, t...))"),
 ("own", "o(a) = 1", "o(t...)"), ("own-ok", "o() = 1\no(a, r...) = o(r...)", "o(t...)"), ("own-ok2", "o() = 1\no(a) = 2\no(a, b, r...) = 3", "o(t...)"),
 ("own-gap", "o() = 1\no(a) = 2\no(a, b, c, r...) = 3", "o(t...)"), ("own-bad", "o() = 1\no(a) = 2\no(a, b, r...) = $BAD", "o(t...)"),
 ("rec", "o() = $BAD\no(a, r...) = o(r...)", "o(t...)"),
 ("isa", "", "t isa Tuple{Int} ? 1 : $BAD"), ("isa2", "", "t isa Tuple{Any,Any} ? $BAD : 1"), ("empty", "", "t === () ? $BAD : 1"), ("isempty", "", "isempty(t) ? $BAD : 1"),
 ("nfields", "", "nfields(t) > 1 ? $BAD : 1"), ("fieldcount", "", "fieldcount(typeof(t)) > 1 ? $BAD : 1"), ("typeof", "", "typeof(t) === Tuple{Int} ? 1 : $BAD"),
 ("params", "", "length(typeof(t).parameters) > 1 ? $BAD : 1"), ("val", "o(::Val{1}) = 1", "o(Val(length(t)))"), ("val-ok", "o(::Val{K}) where {K} = 1", "o(Val(length(t)))"),
 ("sum-ok", "", "(s = 0; for x in t; s += 1; end; s)"), ("last", "", "lastindex(t) > 1 ? $BAD : 1"), ("tail", "", "(isempty(t) || Base.tail(t) === ()) ? 1 : $BAD"),
 ("map-ok", "", "length(map(identity, t))"), ("map", "", "length(map(identity, t)) > 1 ? $BAD : 1"), ("eachindex", "", "length(eachindex(t)) > 1 ? $BAD : 1"),
 ("ntuple", "o(::Tuple{Int}) = 1", "o(ntuple(identity, length(t)))"), ("tup1", "o(::Tuple{Any}) = 1", "o(t)"), ("tup-ok", "o(::Tuple) = 1", "o(t)"),
 ("gen", "@generated o(a...) = length(a) > 1 ? :(push!(Int[], \"x\")[1]) : 1", "o(t...)"), ("string-ok", "", "length(string(length(t)))"),
 ("vararg-min", "o(a, b...) = 1", "o(t...)"), ("apply", "o(f, a...) = f(a...)\nid(a) = 1", "o(id, t...)"), ("closure", "", "(f = () -> length(t) > 1 ? $BAD : 1; f())"),
 ("same", "o(a, b) = 1\nsm(a::Q, b::Q) where {Q} = 1", "length(t) < 2 ? 1 : sm(t[1], t[2])"),
]
one(e) = (while e isa LoadError; e = e.error; end; e)
pat = isempty(ARGS) ? "" : ARGS[1]
let nw = 0, nr = 0, nok = 0, ny = 0, n = 0
for (fn, sig, t, call, wh) in F, (wn, own, body) in W
    name = "$fn/$wn"; occursin(pat, name) || continue
    M = "L_" * replace(name, r"[^A-Za-z0-9]" => "_")
    S = fn == "struct" ? "struct S{N}; t::NTuple{N,Int}; end\nexport S\n" : ""
    src = (mode) -> "module $M$mode\nusing TraitWorld\n$(mode == "" ? "@enforce_fully_typed @trait_module\n" : "")export e\n$S$own\nfunction e($sig)::Int$(isempty(wh) ? "" : " where {$wh}")\n t = $t\n return $body\nend\nend"
    include_string(Main, src("r"))
    runs = map(fn == "open" ? (Any[], Any[1], Any[1, "\"a\""], Any[1, "\"a\"", 2.0, 3]) : (Any[], Any[1], Any[1, 2], Any[1, 2, 1, 2])) do xs
        try Base.invokelatest(include_string, Main, "$(M)r." * replace(call(xs), "M.S" => "$(M)r.S")); "ok" catch err; one(err) isa MethodError ? "MethodError" : string(nameof(typeof(one(err)))) end
    end
    v, why = try include_string(Main, src("")); "pass", "" catch err
        err = one(err); err isa TraitWorld.PackageCheckError ? (string(only(unique(x.verdict for x in err.report.verdicts if x.verdict !== :pass)[1:1])), replace(sprint(showerror, err), r"\s+" => " ")) : ("ERROR", sprint(showerror, err)) end
    wrong = any(==("MethodError"), runs)
    s = v == "pass" ? (wrong ? "WRONG ACCEPTANCE" : "right") : wrong ? "refused rightly" : v == "notyet" ? "not yet" : "WRONG REFUSAL"
    n += 1; nw += s == "WRONG ACCEPTANCE"; nr += s == "WRONG REFUSAL"; ny += s == "not yet"; nok += s in ("right", "refused rightly")
    println(rpad(name, 20), rpad(s, 18), rpad(v, 9), rpad(join(runs, ","), 48), first(replace(why, r".*refused \d+ of \d+ methods" => ""), 200)); flush(stdout)
end
println("lengths: $n cases, $nok decided rightly, $ny not yet, $nr WRONG REFUSAL, $nw WRONG ACCEPTANCE")
end
