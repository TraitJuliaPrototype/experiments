# engrev: random small groups of packages: A (a library, generic), B (types of its own that join its trait and Base's, and calls of A).
#     julia gen.jl <first seed> <n> [show]
# A group that passes both checks is run at every candidate type; each call is also asked as a build (`ask_build`). One line per group.
# WRONG: a call of a passed entry raises a MethodError/TypeError/… or returns another type than declared. NOBUILD: it does not build ahead.
using TraitWorld, Random
const TW = TraitWorld
const ENG = isdefined(TW, :Bounds); include(joinpath(@__DIR__, "variant.jl"))
unwrap_(e) = e isa LoadError ? unwrap_(e.error) : e isa TaskFailedException ? unwrap_(e.task.result) : e
short(x, n = 300) = first(replace(string(x), r"\s+" => " ", r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,10})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1"), n)

# --- typed expressions. Types of the generator: :T :VT :UT :DT(Dict{T,Int}) :CT :PT(Tuple{T,Int}) :I :F :S :B :VI :FT (Callable{Tuple{T},Int})
const R = Ref(Xoshiro(1))
pick(xs) = xs[rand(R[], 1:length(xs))]
coin(p) = rand(R[]) < p
mutable struct Env; vars::Vector{Pair{String,Symbol}}; bound::Symbol; helpers::Vector{Any}; loose::Bool; n::Int; end
const BOUNDS = [:none, :none, :Equatable, :Comparable, :IntegerLike, :FloatLike, :Arithmetic, :Tr, :Tr]
order(b) = b in (:Comparable, :IntegerLike, :FloatLike)
eqs(b) = b in (:Equatable, :Comparable, :IntegerLike, :FloatLike, :Arithmetic)
arith(b) = b in (:IntegerLike, :FloatLike, :Arithmetic)
fl(b) = b === :FloatLike
int(b) = b === :IntegerLike
tr(b) = b === :Tr
# (guard, text): `loose` groups drop the guard now and then
const G = Dict{Symbol,Vector{Any}}(
 :T => Any[(b->true, "identity({T})"), (b->true, "[{T}, {T}][1]"), (b->true, "({T}, {I})[1]"), (b->true, "first({VT})"), (b->true, "{VT}[1]"), (b->true, "{VT}[end]"), (b->true, "last({VT})"),
    (b->true, "Ref({T})[]"), (b->true, "something({UT}, {T})"), (b->true, "ifelse({B}, {T}, {T})"), (b->true, "({B} ? {T} : {T})"), (b->true, "{CT}.v"), (b->true, "unbox({CT})"), (b->true, "deepcopy({T})"),
    (b->true, "{PT}[1]"), (b->true, "pop!({VT})"), (b->true, "(a = {T}, b = {I}).a"), (b->true, "get({DI}, {I}, {T})"), (b->true, "only([{T}])"), (b->true, "let z = {UT}; z === nothing ? {T} : z end"),
    (b->true, "convert(T, {T})"), (b->true, "get!(() -> {T}, {DI}, {I})"), (b->true, "foldl((a, b) -> b, {VT})"), (b->true, "first(Iterators.reverse({VT}))"), (b->true, "fetch(Threads.@spawn({T}))::T"), (b->true, "[{T}][{I}]"),
    (b->true, "maximum(z -> hash(z), {VT}) > 0x01 ? {T} : {T}"), (b->true, "argmax(z -> hash(z), {VT})"), (b->true, "first(sort({VT}; by = hash))"), (b->true, "copy({T})"), (b->true, "{T} isa Int ? {T} : {T}"),
    (arith, "{T} + {T}"), (arith, "{T} * {T}"), (arith, "{T} - {T}"), (b->int(b)||fl(b), "-{T}"), (arith, "zero({T})"), (arith, "zero(T)"), (arith, "one(T)"), (arith, "convert(T, {I})"), (arith, "sum({VT})"), (arith, "oftype({T}, 1)"),
    (arith, "foldl(+, {VT}; init = zero(T))"), (arith, "{T} + 1"), (arith, "2 * {T}"), (arith, "{T}^2"), (arith, "prod({VT})"), (b->int(b)||fl(b), "abs({T})"), (fl, "{T} / {T}"), (fl, "sqrt(abs({T}))"), (fl, "convert(T, {F})"), (fl, "exp({T})"),
    (int, "div({T}, one(T))"), (int, "{T} % {T}"), (int, "gcd({T}, {T})"), (order, "max({T}, {T})"), (order, "min({T}, {T})"), (order, "maximum({VT})"), (order, "sort({VT})[1]"), (order, "clamp({T}, {T}, {T})"), (order, "reduce(max, {VT})"),
    (order, "minimum(z -> z, {VT})"), (order, "partialsort({VT}, 1)"), (tr, "op2({T})"), (tr, "op2({VT}[1])"), (tr, "foldl((a, b) -> op1(a) > op1(b) ? a : b, {VT})"), (tr, "argmax(op1, {VT})")],
 :UT => Any[(b->true, "({B} ? {T} : nothing)"), (b->true, "(isempty({VT}) ? nothing : {T})"), (b->true, "get({DI}, {I}, nothing)"), (b->true, "(z = iterate({VT}); z === nothing ? nothing : z[1])"), (b->true, "{UT}")],
 :B => Any[(b->true, "isequal({T}, {T})"), (b->true, "{T} === {T}"), (b->true, "isempty({VT})"), (b->true, "haskey({DT}, {T})"), (b->true, "{T} isa Int"), (b->true, "{T} isa AbstractString"), (b->true, "isnothing({T})"), (b->true, "ismissing({T})"),
    (b->true, "{I} > {I}"), (b->true, "any(isnothing, {VT})"), (b->true, "any(z -> isequal(z, {T}), {VT})"), (b->true, "allunique({VT})"), (b->true, "startswith({S}, \"1\")"), (b->true, "!{B}"), (b->true, "{B} && {B}"), (b->true, "{I} == {I}"), (b->true, "isequal({VT}, {VT})"),
    (b->true, "T === Int"), (b->true, "T <: Number"), (b->true, "isbitstype(T)"), (b->true, "in({T}, Set({VT}))"), (b->true, "isassigned({VT}, 1)"), (b->true, "isequal(({T}, 1), ({T}, 1))"), (b->true, "iseven({I})"),
    (eqs, "{T} == {T}"), (eqs, "{T} != {T}"), (eqs, "{T} in {VT}"), (eqs, "{VT} == {VT}"), (eqs, "any(==({T}), {VT})"), (eqs, "({T}, 1) == ({T}, 1)"), (order, "{T} < {T}"), (order, "isless({T}, {T})"), (order, "issorted({VT})"), (order, "{T} <= {T}"),
    (b->int(b)||fl(b), "iszero({T})"), (int, "iseven({T})"), (fl, "isnan({T})"), (tr, "op1({T}) > 0"), (order, "isless(({T}, 1), ({T}, 2))"), (b->int(b)||fl(b), "{T} > 0"), (arith, "{T} == 1")],
 :I => Any[(b->true, "{i}"), (b->true, "1"), (b->true, "2"), (b->true, "length({VT})"), (b->true, "length({S})"), (b->true, "length({DT})"), (b->true, "{PT}[2]"), (b->true, "Int(hash({T}) % 7)"), (b->true, "length(unique({VT}))"), (b->true, "length(Set({VT}))"),
    (b->true, "{I} + {I}"), (b->true, "count(z -> isequal(z, {T}), {VT})"), (b->true, "something(findfirst(z -> isequal(z, {T}), {VT}), 0)"), (b->true, "({T} isa Int ? 1 : 2)"), (b->true, "let z = {T}; z isa Int ? z : 0 end"), (b->true, "get({DT}, {T}, 0)"),
    (b->true, "let z = {T}; z isa AbstractString ? length(z) : 0 end"), (b->true, "{FT}({T})"), (b->true, "sum({FT}, {VT}; init = 0)"), (b->true, "sum({VI}; init = 0)"), (b->true, "tag({CT})"), (b->true, "let z = {T}; z isa Tr ? op1(z) : 0 end"), (b->true, "nfields({T})"),
    (b->true, "let z = {T}; z isa Number ? 1 : 0 end"), (b->true, "let z = {T}; z isa Vector{Int} ? length(z) : 0 end"), (b->true, "mapreduce({FT}, +, {VT}; init = 0)"), (b->true, "length(collect(enumerate({VT})))"), (b->true, "length(collect(zip({VT}, {VI})))"),
    (b->true, "size({VT}, 1)"), (b->true, "lastindex({VT})"), (b->true, "sizeof(T)"), (b->true, "length([z for z in {VT} if isequal(z, {T})])"), (b->true, "foldl((a, z) -> a + {FT}(z), {VT}; init = 0)"), (b->true, "ndims({VT})"), (b->true, "let z = {T}; z isa Tuple ? length(z) : 1 end"),
    (int, "Int({T})"), (int, "{T} % Int"), (eqs, "count(==({T}), {VT})"), (eqs, "something(findfirst(==({T}), {VT}), 0)"), (order, "searchsortedfirst({VT}, {T})"), (order, "sortperm({VT})[1]"), (order, "argmax({VT})"), (order, "cmp({T}, {T})"), (fl, "trunc(Int, {T})"), (fl, "round(Int, {T})"),
    (tr, "op1({T})"), (tr, "sum(op1, {VT}; init = 0)"), (tr, "sum(op1(z) for z in {VT}; init = 0)"), (tr, "op1(op2({T}))"), (tr, "maximum(op1, {VT}; init = 0)")],
 :F => Any[(b->true, "1.5"), (b->true, "{I} / 2"), (b->true, "{F} * 0.5"), (b->true, "sqrt(abs({F}))"), (b->true, "Float64({I})"), (b->int(b), "Float64({T})"), (b->true, "sum(Float64[1.0, {F}])"), (b->true, "let z = {T}; z isa Float64 ? z : 0.0 end"), (b->true, "parse(Float64, \"1.5\")")],
 :S => Any[(b->true, "{s}"), (b->true, "\"a\""), (b->true, "string({T})"), (b->true, "repr({T})"), (b->true, "\"<\$({T})>\""), (b->true, "string({VT})"), (b->true, "sprint(show, {T})"), (b->true, "join({VT}, \",\")"), (b->true, "lowercase({S})"), (b->true, "string({I})"),
    (b->true, "string({T}, {I})"), (b->true, "{S} * {S}"), (b->true, "string(typeof({T}))"), (b->true, "join(string.({VT}), \"-\")"), (b->true, "join([string(z) for z in {VT}])"), (b->true, "string(({T}, {I}))"), (b->true, "string({UT})"), (b->true, "string({F})"), (b->true, "repr({VT})"), (b->true, "string({CT})"),
    (b->true, "string(nameof(T))"), (b->true, "string({DT})"), (b->true, "lpad(string({T}), 4)"), (b->true, "string(T)"), (tr, "op3({T})"), (tr, "join((op3(z) for z in {VT}), \",\")"), (tr, "join(map(op3, {VT}))")],
 :VT => Any[(b->true, "{v}"), (b->true, "[{T}, {T}]"), (b->true, "copy({VT})"), (b->true, "push!(copy({VT}), {T})"), (b->true, "vcat({VT}, {VT})"), (b->true, "reverse({VT})"), (b->true, "filter(z -> isequal(z, {T}), {VT})"), (b->true, "T[z for z in {VT}]"), (b->true, "[z for z in {VT}]"),
    (b->true, "fill({T}, 2)"), (b->true, "map(identity, {VT})"), (b->true, "map(z -> z, {VT})"), (b->true, "collect({VT})"), (b->true, "unique({VT})"), (b->true, "{VT}[1:1]"), (b->true, "T[]"), (b->true, "append!(T[], {VT})"), (b->true, "sort({VT}; by = hash)"), (b->true, "collect(T, {VT})"), (b->true, "collect(keys({DT}))"),
    (b->true, "Vector{(T)}(undef, 0)"), (b->true, "repeat({VT}, 2)"), (b->true, "setindex!(copy({VT}), {T}, 1)"), (b->true, "[a for (a, b) in zip({VT}, {VI})]"), (b->true, "vcat({T}, {VT})"), (b->true, "insert!(copy({VT}), 1, {T})"), (b->true, "collect(Set({VT}))"), (b->true, "[{VT}; {T}]"), (b->true, "collect(values({DI}))"),
    (b->true, "sort({VT}; lt = (a, b) -> hash(a) < hash(b))"), (b->true, "[{T} for _ in 1:2]"), (b->true, "copyto!(similar({VT}), {VT})"), (b->true, "resize!(copy({VT}), 1)"), (b->true, "collect(Iterators.take({VT}, 1))"), (b->true, "collect(skipmissing({VT}))"), (b->true, "map(first, [({T}, 1)])"),
    (order, "sort({VT})"), (order, "sort!(copy({VT}); rev = true)"), (arith, "{VT} .+ {VT}"), (arith, "map(+, {VT}, {VT})"), (arith, "zeros(T, 2)"), (arith, "{T} .* {VT}"), (arith, "cumsum({VT})"), (arith, "[z + z for z in {VT}]"), (arith, "accumulate(+, {VT})"), (tr, "map(op2, {VT})"), (tr, "op2.({VT})"), (tr, "sort({VT}; by = op1)")],
 :VI => Any[(b->true, "[1, 2, 3]"), (b->true, "[{I}, {I}]"), (b->true, "collect(1:{I})"), (b->true, "map({FT}, {VT})"), (b->true, "[{FT}(z) for z in {VT}]"), (b->true, "{FT}.({VT})"), (b->true, "collect(eachindex({VT}))"), (b->true, "findall(z -> isequal(z, {T}), {VT})"), (b->true, "collect(values({DT}))"), (tr, "map(op1, {VT})"), (tr, "[op1(z) for z in {VT}]"), (tr, "op1.({VT})")],
 :DT => Any[(b->true, "Dict{T,Int}()"), (b->true, "Dict({T} => {I})"), (b->true, "Dict(zip({VT}, 1:length({VT})))"), (b->true, "Dict(z => 1 for z in {VT})"), (b->true, "copy({DT})"), (b->true, "merge({DT}, {DT})"), (b->true, "Dict{T,Int}({T} => 1)"), (b->true, "filter(p -> p.second > 1, {DT})")],
 :DI => Any[(b->true, "Dict{Int,T}()"), (b->true, "Dict(1 => {T})"), (b->true, "Dict(i => z for (i, z) in enumerate({VT}))"), (b->true, "Dict(pairs({VT}))")],
 :CT => Any[(b->true, "Box1({T}, {I})"), (b->true, "Box1{(T)}({T}, {I})"), (b->true, "rebox({CT})")],
 :PT => Any[(b->true, "({T}, {I})"), (b->true, "tuple({T}, 3)"), (b->true, "reverse(({I}, {T}))"), (b->true, "first(collect(zip({VT}, {VI})))")],
 :FT => Any[(b->true, "{f}"), (tr, "op1"), (b->true, "(z -> {I})")])
const LEAF = Dict(:T => ["x", "y"], :VT => ["v"], :I => ["i", "1", "2"], :F => ["0.5"], :S => ["s", "\"b\""], :B => ["true", "(i > 1)"], :UT => ["u"], :VI => ["[1, 2]"], :DT => ["Dict{T,Int}()"], :DI => ["Dict{Int,T}()"], :CT => ["Box1(x, 1)"], :PT => ["(x, 1)"], :FT => ["(z -> 1)"])
# `FILTER=1`: the templates that `table.sh` found refused alone at a bound are left out, so that more groups pass (`logs/table-on`)
const LF0 = Dict(:T => "x", :VT => "v", :I => "i", :F => "0.5", :S => "s", :B => "(i > 1)", :UT => "u", :VI => "w", :DT => "d", :DI => "di", :CT => "c", :PT => "(x, i)", :FT => "f")
fill0(s) = replace(s, r"\{([A-Zifvs]+)\}" => m -> (k = m[2:end-1]; get(LF0, Symbol(k), k)))
const REFUSED = Set{Tuple{String,String,String}}()
if get(ENV, "FILTER", "") == "1"
    for f in readdir(joinpath(@__DIR__, "logs/table-on"); join = true), l in eachline(f)
        a = split(l, '\t'); length(a) > 3 && a[4] == "refused" && push!(REFUSED, (a[1], a[2], a[3]))
    end
end
vars(e::Env, t) = [n for (n, s) in e.vars if s === t]
function ex(e::Env, t::Symbol, d::Int)
    vs = vars(e, t)
    if d <= 0 || coin(0.25)
        return isempty(vs) ? pick(LEAF[t]) : pick(vs)
    end
    hs = [h for h in e.helpers if h.ret === t && (h.bound === :none || h.bound === e.bound || e.loose && coin(0.3))]
    if !isempty(hs) && coin(0.25)
        h = pick(hs); return string(h.name, "(", join([ex(e, a, d - 1) for a in h.args], ", "), ")")
    end
    for _ in 1:20
        g, s = pick(G[t])
        (g(e.bound) || (e.loose && coin(0.08))) || continue
        f0 = fill0(s); ((string(t), string(e.bound), f0) in REFUSED || (string(t), "none", f0) in REFUSED) && !coin(0.02) && continue
        return replace(s, r"\{([A-Zifvs]+)\}" => m -> (k = m[2:end-1]; k == "i" ? (w = vars(e, :I); isempty(w) ? "1" : pick(w)) : k == "f" ? ex(e, :FT, 0) : k == "v" ? ex(e, :VT, 0) : k == "s" ? ex(e, :S, 0) : ex(e, Symbol(k), d - 1)))
    end
    return isempty(vs) ? pick(LEAF[t]) : pick(vs)
end
const JT = Dict(:T => "T", :VT => "Vector{T}", :UT => "Union{Nothing,T}", :DT => "Dict{T,Int}", :CT => "Box1{T}", :PT => "Tuple{T,Int}", :I => "Int", :F => "Float64", :S => "String", :B => "Bool", :VI => "Vector{Int}", :FT => "Callable{Tuple{T},Int}", :DI => "Dict{Int,T}")
fresh(e) = string("w", e.n += 1)
function stmts(e::Env, n::Int, d::Int, ind = "    ")
    out = String[]
    for _ in 1:n
        r = rand(R[])
        if r < 0.5
            t = pick([:T, :T, :I, :S, :VT, :UT, :B, :DT, :CT, :PT, :VI, :F]); v = fresh(e); push!(out, ind * v * " = " * ex(e, t, d)); push!(e.vars, v => t)
        elseif r < 0.62
            c = ex(e, :B, d - 1); k = length(e.vars); a = stmts(e, 1, d - 1, ind * "    "); resize!(e.vars, k)
            push!(out, ind * "if " * c); append!(out, a); push!(out, ind * "end")
        elseif r < 0.74
            v = fresh(e); acc = fresh(e); t = pick([:I, :S, :T]); push!(out, ind * acc * " = " * ex(e, t, 1)); k = length(e.vars)
            push!(e.vars, v => :T); push!(e.vars, acc => t); o = [ind * "for " * v * " in " * ex(e, :VT, 1), ind * "    " * acc * " = " * ex(e, t, d - 1), ind * "end"]; resize!(e.vars, k); push!(e.vars, acc => t); append!(out, o)
        elseif r < 0.82
            v = fresh(e); t = pick([:I, :S, :T]); push!(out, ind * v * " = try\n" * ind * "    " * ex(e, t, d - 1) * "\n" * ind * "catch\n" * ind * "    " * ex(e, t, 1) * "\n" * ind * "end"); push!(e.vars, v => t)
        elseif r < 0.9
            v = fresh(e); push!(out, ind * v * " = " * ex(e, :UT, 1)); k = length(e.vars); push!(e.vars, v => :T); w = fresh(e)
            push!(out, ind * w * " = " * v * " === nothing ? " * ex(Env(e.vars[1:k], e.bound, e.helpers, e.loose, e.n), :I, 1) * " : " * ex(e, :I, d - 1)); resize!(e.vars, k); push!(e.vars, w => :I)
        else
            v = pick(vars(e, :VT)); push!(out, ind * "push!(" * v * ", " * ex(e, :T, d - 1) * ")")
        end
    end
    return out
end
function func(name, helpers, loose)
    b = pick(BOUNDS); args = [:T; [pick([:T, :VT, :I, :UT, :S, :DT, :FT, :CT, :VT]) for _ in 1:rand(R[], 1:3)]]
    :VT in args || push!(args, :VT)
    names = [string("a", k) for k in eachindex(args)]
    e = Env([n => t for (n, t) in zip(names, args)], b, helpers, loose, 0)
    # leaves name fixed variables
    pre = ["    x = a1", "    y = " * pick(names[args .=== :T]), "    v = " * pick(names[args .=== :VT]), "    i = " * (:I in args ? pick(names[args .=== :I]) : "2"), "    s = " * (:S in args ? pick(names[args .=== :S]) : "\"st\""), "    u = " * (:UT in args ? pick(names[args .=== :UT]) : "(i > 1 ? x : nothing)")]
    push!(e.vars, "x" => :T, "y" => :T, "v" => :VT, "i" => :I, "s" => :S, "u" => :UT)
    body = stmts(e, rand(R[], 1:4), 2)
    ret = pick([:T, :I, :S, :VT, :UT, :B, :F, :DT, :CT, :PT, :VI])
    w = b === :none ? "T" : string("T<:", b === :Equatable ? "Base.Equatable" : b)
    text = string("function ", name, "(", join([n * "::" * JT[t] for (n, t) in zip(names, args)], ", "), ")::", JT[ret], " where {", w, "}\n", join(pre, "\n"), "\n", join(body, "\n"), "\n    return ", ex(e, ret, 2), "\nend\n")
    return (; name, bound = b, args, ret, text)
end
# --- the types of B, with the methods and memberships it gives them
function btype(k)
    P = "P$k"; par = coin(0.35); W = par ? P * "{E}" : P; wh = par ? " where {E}" : ""
    m(sig, r, body) = string("function ", sig, "::", r, wh, "\n    return ", body, "\nend\n")
    o = string("struct ", W, "\n    a::Int\n", par ? "    e::E\n" : "", "end\n"); mem = Set{Symbol}([:none])
    bad(good, odd) = coin(0.12) ? pick(odd) : good
    if coin(0.7); o *= m("Base.:(==)(p::$W, q::$W)", bad("Bool", ["Any", "Union{Bool,Missing}"]), bad("p.a == q.a", ["p.a > 5 ? missing : p.a == q.a"])); coin(0.8) && (push!(mem, :Equatable); o *= "@implement Base.Equatable $W$wh\n"); end
    coin(0.4) && (o *= m("Base.hash(p::$W, h::UInt)", bad("UInt", ["Int"]), bad("hash(p.a, h)", ["1", "h"])))
    coin(0.3) && (o *= m("Base.isequal(p::$W, q::$W)", "Bool", bad("isequal(p.a, q.a)", ["missing", "1"])))
    if coin(0.5); o *= m("Base.isless(p::$W, q::$W)", bad("Bool", ["Any"]), bad("isless(p.a, q.a)", ["1"])); :Equatable in mem && coin(0.8) && (push!(mem, :Comparable); o *= "@implement Comparable $W$wh\n"); end
    coin(0.4) && (o *= m("Base.show(io::IO, p::$W)", bad("Nothing", ["Any"]), bad("print(io, \"P\", p.a)", ["1", "write(io, \"x\")"])))
    coin(0.2) && (o *= m("Base.copy(p::$W)", pick([W, "Int"]), pick(["p", "p.a"])))
    coin(0.15) && (o *= m("Base.length(p::$W)", "Int", "p.a"))
    coin(0.15) && (o *= m("Base.string(p::$W)", bad("String", ["Any"]), "\"q\""))
    coin(0.15) && (o *= m("Base.convert(::Type{$W}, i::Int)", W, par ? "throw(ArgumentError(\"no\"))" : "$W(i)"))
    coin(0.1) && (o *= m("Base.iterate(p::$W)", "Union{Nothing,Tuple{Int,Int}}", "(p.a, 1)") * m("Base.iterate(p::$W, s::Int)", "Union{Nothing,Tuple{Int,Int}}", "nothing"))
    coin(0.1) && (o *= m("Base.deepcopy_internal(p::$W, d::IdDict)", W, "p"))
    if !par && coin(0.4)
        for f in ("+", "*", "-"); o *= m("Base.:($f)(p::$W, q::$W)", W, bad("$W(p.a $f q.a)", ["p.a"])); end
        o *= m("Base.zero(::Type{$W})", W, "$W(0)") * m("Base.one(::Type{$W})", W, "$W(1)") * m("$W(p::$W)", W, "p")
        coin(0.6) && (o *= "Base.convert(::Type{$W}, i::Int)::$W = $W(i)\nBase.convert(::Type{$W}, p::$W)::$W = p\n")
        coin(0.7) && (push!(mem, :Arithmetic); o *= "@implement Arithmetic $W\n")
    end
    if coin(0.75)
        o *= m("op1(p::$W)", "Int", "p.a") * m("op2(p::$W)", W, par ? "$P(p.a + 1, p.e)" : "$P(p.a + 1)"); coin(0.3) && (o *= m("op3(p::$W)", "String", "string(p.a)"))
        o *= "@implement Tr $W$wh\n"; push!(mem, :Tr)
    end
    vals = par ? ["$P(1, 2.5)", "$P(7, 0.5)"] : ["$P(1)", "$P(7)"]
    return (; name = par ? "$P{Float64}" : P, vals, mem, text = o)
end
const BASET = [(name = "Int", vals = ["1", "3"], mem = Set([:none, :Equatable, :Comparable, :IntegerLike, :Arithmetic])), (name = "UInt8", vals = ["0x01", "0x03"], mem = Set([:none, :IntegerLike])),
    (name = "Float64", vals = ["1.5", "2.5"], mem = Set([:none, :Equatable, :Comparable, :FloatLike, :Arithmetic])), (name = "Float32", vals = ["1.5f0", "2.5f0"], mem = Set([:FloatLike])), (name = "String", vals = ["\"1\"", "\"q\""], mem = Set([:none, :Equatable, :Comparable])),
    (name = "Symbol", vals = [":a", ":b"], mem = Set([:none])), (name = "Vector{Int}", vals = ["[1]", "[2, 3]"], mem = Set([:none])), (name = "Missing", vals = ["missing", "missing"], mem = Set([:none])), (name = "Nothing", vals = ["nothing", "nothing"], mem = Set([:none])),
    (name = "Tuple{Int,String}", vals = ["(1, \"a\")", "(2, \"b\")"], mem = Set([:none])), (name = "Union{Int,String}", vals = ["1", "\"b\""], mem = Set([:none])), (name = "Rational{Int}", vals = ["1//2", "3//2"], mem = Set([:Arithmetic])), (name = "BigInt", vals = ["big(1)", "big(3)"], mem = Set([:IntegerLike]))]
const LIBHEAD = """
@trait Tr begin
    op1(t::Tr)::Int
    op2(t::Tr)::Self
    op3(t::Tr)::String = "d"
end
struct Box1{T}
    v::T
    n::Int
end
unbox(b::Box1{T})::T where {T} = b.v
"""
const LIBHEAD2 = """
function unbox(b::Box1{T})::T where {T}
    return b.v
end
tag(b::Box1)::Int = b.n
function rebox(b::Box1{T})::Box1{T} where {T}
    return Box1(b.v, b.n + 1)
end
"""
function group(seed)
    R[] = Xoshiro(seed); loose = coin(get(ENV, "FILTER", "") == "1" ? 0.1 : 0.5); hs = Any[]
    for k in 1:rand(R[], 1:3); push!(hs, func("g$k", copy(hs), loose)); end
    A = string("export Tr, op1, op2, op3, Box1, unbox, tag, rebox, ", join([h.name for h in hs], ", "), "\n", replace(LIBHEAD, "unbox(b::Box1{T})::T where {T} = b.v\n" => ""), LIBHEAD2, join([h.text for h in hs]))
    ts = [btype(k) for k in 1:rand(R[], 1:2)]
    B = string("export ", join(["P$k" for k in eachindex(ts)], ", "), "\n", join([t.text for t in ts]))
    calls = Any[]
    for h in hs, t in Any[ts; BASET]
        h.bound in t.mem || continue
        a(k, i) = (V = t.vals[i]; T = t.name; k === :T ? V : k === :VT ? "$T[$(t.vals[1]), $(t.vals[2])]" : k === :UT ? (coin(0.5) ? V : "nothing") : k === :I ? "2" : k === :S ? "\"s\"" : k === :DT ? "Dict{$T,Int}($V => 1)" : k === :CT ? "Box1{$T}($V, 1)" : k === :FT ? "(z -> 1)" : error(k))
        push!(calls, (; f = h.name, T = t.name, ret = h.ret, args = [a(k, pick([1, 2])) for k in h.args]))
    end
    return A, B, calls
end
const BAD = Any[MethodError, TypeError, UndefVarError, FieldError, CanonicalIndexError, TW.NotFullyTypedError]
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
why(e) = (e = unwrap_(e); short(join(split(sprint(showerror, e), '\n')[(e isa TW.PackageCheckError ? 2 : 1):end], " / "), 700))
load(M, n, t) = try quiet(() -> Base.invokelatest(include_string, Main, "module $n\nusing TraitWorld\n$t\nend")); "" catch e; string(nameof(typeof(unwrap_(e))), " ", why(e)) end
function runcalls(P, calls; build = true)
    out = String[]; bad = 0; nob = 0
    for c in calls
        x = string(c.f, "(", join(c.args, ", "), ")")
        r = try
            v = Base.invokelatest(include_string, P, "let T = $(c.T); r = $x; r isa $(JT[c.ret]) || error(\"RESULT \", typeof(r)); end"); ""
        catch e
            e = unwrap_(e); any(T -> e isa T, BAD) || (e isa ErrorException && startswith(e.msg, "RESULT")) ? string("RAISES ", nameof(typeof(e)), " ", short(sprint(showerror, e), 220)) : ""
        end
        isempty(r) || (bad += 1; push!(out, "$x @$(c.T) $r"))
        if build && ENG
            a = try
                vals = Base.invokelatest(() -> Any[Core.eval(P, Meta.parse(z)) for z in c.args])
                # (at the declared argument types: a union's or an `Any`'s call at its values)
                Base.invokelatest(TW.Bounds.ask_build, Tuple{Core.Typeof(Core.eval(P, Symbol(c.f))), map(Core.Typeof, vals)...}, Base.get_world_counter(), TW._build_base())
            catch e; (; state = :raised, why = sprint(showerror, unwrap_(e))) end
            a.state === :builds || (nob += 1; push!(out, "$x @$(c.T) NOBUILD $(a.state) $(short(a.why, 260))"))
        end
    end
    return bad, nob, out
end
function one(seed, sh)
    A, B, calls = group(seed); t0 = time()
    mode = "@enforce_fully_typed @trait_module\n"
    sh && println("# A\n", A, "# B\n", B, "# calls\n", join([string(c.f, "(", join(c.args, ", "), ")") for c in calls], "\n"))
    ra = load(Main, "A$seed", mode * A)
    if !isempty(ra)
        # refused: does any run at any candidate go wrong? (the same text, plain)
        verdict = "A refused"; b = load(Main, "Q$seed", "@trait_module checks = false\n" * A)
        isempty(b) || (b = load(Main, "Q$(seed)b", A))
        return println(join((seed, verdict, "", round(time() - t0; digits = 1), ra), '\t'))
    end
    rb = load(Main, "B$seed", string(mode, "using ..A$seed\nimport ..A$seed: op1, op2, op3\n", B))
    P = Module(Symbol("Prog$seed")); Core.eval(P, :(using TraitWorld)); Base.invokelatest(Core.eval, P, Meta.parse("using Main.A$seed")); isempty(rb) && Base.invokelatest(Core.eval, P, Meta.parse("using Main.B$seed"))
    cs = isempty(rb) ? calls : [c for c in calls if !startswith(c.T, "P")]
    bad, nob, out = runcalls(P, cs)
    println(join((seed, isempty(rb) ? "pass" : "B refused", bad > 0 ? "WRONG $bad" : nob > 0 ? "NOBUILD $nob" : "ok $(length(cs))", round(time() - t0; digits = 1), rb, join(out, " ;; ")), '\t'))
end
const S0, N = parse(Int, ARGS[1]), parse(Int, ARGS[2])
for s in S0:S0+N-1
    try one(s, length(ARGS) > 2) catch e; println(s, "\tHARNESS\t\t\t", short(sprint(showerror, unwrap_(e)), 500)) end
    flush(stdout)
end
