# members.jl: does each member keep what the stage's declarations would state? Every type of Base, the standard libraries and the packages an environment holds.
#     members.sh <env> [package…]
# A type with parameters is asked at the values of a pool that its bounds take. `keeps` is asked of a value where one can be made, else of Julia's inference.
import Logging, Test
pkgs = filter(p -> p != "-", ARGS)
for p in pkgs
    try; @eval Main import $(Symbol(p)); catch e; println("NOTLOADED\t", p, "\t", first(split(sprint(showerror, e), '\n'))); end
end
seen = Set{Any}()
function under(@nospecialize(S), out = Any[])
    S in seen && return out; push!(seen, S)
    for U in Base.invokelatest(subtypes_, S); push!(out, U); under(U, out); end
    return out
end
using InteractiveUtils
subtypes_(S) = subtypes(S)
const POOL = Any[Float64, Float32, Int, Int8, Bool, BigInt, Nothing, 1, 2, 8, 7, UInt8, true, false, Vector{Float64}, Matrix{Float64}, UnitRange{Int}, Tuple{Int}, Tuple{Int,Int}, Tuple{}, Tuple{UnitRange{Int}}, String, typeof(identity)]
function insts(@nospecialize(U); most = 12)
    isconcretetype(U) && return Any[U]
    U isa UnionAll || return Any[]
    out = Any[]; tries = Ref(0)
    function go(V)
        (length(out) >= most || tries[] > 4000) && return
        if !(V isa UnionAll); isconcretetype(V) && push!(out, V); return; end
        for p in POOL
            tries[] += 1
            W = try; V{p}; catch; continue; end
            go(W)
        end
    end
    go(U); return out
end
own(T) = (m = parentmodule(T); while parentmodule(m) !== m; m = parentmodule(m); end; string(m === Core || m === Main ? Base : m))
value(T) = (for f in (() -> Base.invokelatest(one, T), () -> Base.invokelatest(T, 1), () -> Base.invokelatest(zero, T)); v = try; f(); catch; continue; end; v isa T && return v; end; nothing)
# "keeps", "other: <type>", "none" (no method), "raises"
function asked(ok, f, args...)
    v = try; Base.invokelatest(f, args...)
    catch e; return e isa MethodError ? "none" : e isa StackOverflowError ? "raises StackOverflow" : "raises"; end
    ok(typeof(v)) ? "keeps" : "other: " * string(typeof(v))
end
rows = Dict{Tuple{String,String},Vector{String}}()
say(decl, r, T) = push!(get!(() -> String[], rows, (decl, r)), string(own(T), ".", T))
short(r) = startswith(r, "other") ? "other type" : startswith(r, "raises") ? "raises" : r
detail = String[]
function row(decl, T, r); say(decl, short(r), T); short(r) in ("keeps",) || push!(detail, "$decl\t$(own(T)).$T\t$r"); end

reals = Any[]; for U in under(Number); append!(reals, insts(U)); end; unique!(reals)
for T in reals
    x = value(T); x === nothing && (say("(no value made)", "-", T); continue)
    T <: Real && row("Float64(x)::Float64, x <: Real", T, asked(==(Float64), Float64, x))
    T <: Real && row("convert(Float64, x)::Float64, x <: Real", T, asked(==(Float64), convert, Float64, x))
    Base.invokelatest(<:, T, Base.IntegerLike) && row("convert(Int, x)::Int, x <: IntegerLike", T, asked(==(Int), convert, Int, x))
    row("convert(T, ::Int)::T", T, asked(==(T), convert, T, 1))
    row("convert(T, ::Float64)::T", T, asked(==(T), convert, T, 0.5))
    fl = T <: Real && all(f -> asked(==(T), f, x) == "keeps", (sqrt, eps, float)) && asked(==(T), /, x, x) == "keeps"
    isfl = T <: Real && Base.invokelatest(<:, T, Base.FloatLike)
    if fl || isfl
        for (n, f) in (("+", +), ("-", -), ("*", *), ("/", /), ("max", max), ("min", min)), (o, a) in (("x $n a", (x, 0.5)), ("a $n x", (0.5, x)))
            row("float by its operations: $n beside a Float64 is T or Float64", T, asked(R -> R === T || R === Float64, f, a...))
            row("float by its operations: $n beside a Float64 is T", T, asked(==(T), f, a...))
        end
        for f in (<, <=, ==); row("float by its operations: < <= == beside a Float64 is Bool", T, asked(==(Bool), f, x, 0.5)); end
    elseif asked(==(T), +, x, x) == "keeps" && asked(==(T), *, x, x) == "keeps"
        for f in (+, *); row("other numbers: + * beside a Float64 is T or Float64", T, asked(R -> R === T || R === Float64, f, x, 0.5)); end
    end
end
inf(f, ts...) = try; Base.infer_return_type(f, Tuple{ts...}); catch; Any; end
judge(R, ok, may) = R === Union{} ? "no method or raises" : ok(R) ? "keeps" : may(R) ? "not inferred" : "other: " * string(R)
for (A, what) in ((AbstractArray, "array"), (AbstractDict, "dict"), (AbstractSet, "set"), (AbstractString, "string"))
    empty!(seen); ts = Any[]; for U in under(A); append!(ts, insts(U; most = 4)); end; unique!(ts)
    for T in ts
        E = try; eltype(T); catch; continue; end; E === Union{} && continue
        row("isempty(::$what)::Bool", T, judge(inf(isempty, T), ==(Bool), R -> Bool <: R))
        A === AbstractString && for f in (length, ncodeunits); row("$f(::string)::Int", T, judge(inf(f, T), ==(Int), R -> Int <: R)); end
        if A !== AbstractString
            r = judge(inf(length, T), ==(Int), R -> typeintersect(R, Int) !== Union{}); row("length(::$what)::Int", T, r == "not inferred" || startswith(r, "no m") ? r : r)
        end
        if A === AbstractArray
            r = judge(inf(getindex, T, Int), R -> R <: E, R -> typeintersect(R, E) !== Union{}); row("getindex(::array{T}, ::Int)::T", T, r)
            r = judge(inf(similar, T), R -> R <: AbstractArray{E}, R -> typeintersect(R, AbstractArray{E}) !== Union{}); row("similar(::array{T})::AbstractArray{T}", T, r)
        elseif A === AbstractString
            row("String(s)::String", T, judge(inf(String, T), ==(String), R -> String <: R)); row("string(s)::AbstractString", T, judge(inf(string, T), R -> R <: AbstractString, R -> AbstractString <: R)); continue
        end
        r = judge(inf(iterate, T), R -> R <: Union{Nothing, Tuple{E, Any}}, R -> typeintersect(R, Union{Nothing, Tuple{E, Any}}) !== Union{}); row("iterate(::$what) an item of its eltype", T, r)
    end
end
# the methods of a function of one argument, each at its own signature
function bymethod(decl, f, sig, ok)
    for m in methods(f, sig)
        R = try; Base.code_typed_by_type(m.sig; optimize = false)[1][2]; catch; Any; end
        say(decl, R === Union{} ? "raises" : ok(R) ? "keeps" : "not inferred: $R", m.sig isa DataType && length(m.sig.parameters) > 1 ? m.sig.parameters[end] isa DataType ? m.sig.parameters[end] : Any : Any)
        ok(R) || push!(detail, "$decl\t$(m)\t$R")
    end
end
bymethod("string(x)::AbstractString, by method", string, Tuple{Any}, R -> R <: AbstractString)
bymethod("copy(::AbstractArray)::AbstractArray, by method", copy, Tuple{AbstractArray}, R -> R <: AbstractArray)
bymethod("haskey(::IO, ::Any)::Bool, by method", haskey, Tuple{IO, Any}, R -> R <: Bool)
bymethod("get(::IO, ::Any, d) `d`'s type at a Bool, by method", (io, k, d) -> get(io, k, d), Tuple{IO, Any, Bool}, R -> true)
for m in methods(get, Tuple{IO, Any, Any}); push!(detail, "get(::IO, ::Any, ::Any)\t$m\t"); end
empty!(seen)
for U in under(Base.CoreLogging.AbstractLogger); isabstracttype(Base.unwrap_unionall(U)) && continue
    say("a logger has shouldlog, handle_message, min_enabled_level", all(((f, n),) -> !isempty(methods(f, Tuple{U, ntuple(_ -> Any, n)...})), ((Base.CoreLogging.shouldlog, 4), (Base.CoreLogging.handle_message, 7), (Base.CoreLogging.min_enabled_level, 0))) ? "keeps" : "lacks one", U)
    for (f, n, ok) in ((Base.CoreLogging.shouldlog, 4, R -> R === Bool), (Base.CoreLogging.min_enabled_level, 0, R -> R <: Base.CoreLogging.LogLevel), (Base.CoreLogging.catch_exceptions, 0, R -> R === Bool))
        row("$f's result at a logger", U, judge(inf(f, U, ntuple(_ -> Any, n)...), ok, R -> !(R isa DataType && isconcretetype(R))))
    end
end
for ((d, r), v) in sort(collect(rows); by = x -> x[1])
    by = Dict{String,Int}(); for s in v; o = first(split(s, '.')); by[o] = get(by, o, 0) + 1; end
    println("DECL\t", d, "\t", r, "\t", length(v), "\t", join(["$k $n" for (k, n) in sort(collect(by); by = last, rev = true)][1:min(end, 8)], ", "), r == "keeps" ? "" : "\t" * join(unique(v)[1:min(end, 6)], " "))
end
foreach(d -> println("AT\t", d), unique(detail))
