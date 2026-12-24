# Gate (findings 762, 763, stage prt): a program that prints an array, a dictionary, a tuple or a table of them is fully typed, and so is one that
# reads a file's lines.
# 1. Values by `println`, interpolation, `show`, the prompt's form, `join`, with `:compact` and `:limit` set by the program.
# 2. A property is read at the type of its default, where only `IO` is known of the stream too; at a default `nothing` untyped.
# 3. `eachline` and `readlines`; an `EachLine` that ends in a function of the program's own.
# 4. The session is as before: Base's methods, their settings, the declared results of `get` and `haskey`, the text it prints.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n273_values_printed.jl
using TraitWorld
bad = String[]; must(what, ok) = ok || push!(bad, what)
const FUNS = Any[Base.show, Base.print, Base.get, Base.haskey, Base.join, Base.eachline, Base.getproperty, Base.print_matrix, Base._print_matrix, Base.print_matrix_row, Base._show_nd,
    Base._show_nonempty, Base.alignment, Base.typeinfo_prefix, Base.typeinfo_implicit, Base.show_delim_array, Base.textwidth, Base.iterate, Core.Pair, Base.EachLine]
state(f) = (Set((objectid(m), m.nospecialize) for m in methods(f)), isdefined(typeof(f).name, :declared) ? typeof(f).name.declared : Core.svec(), typeof(f).name.max_args)
const BEFORE = map(state, FUNS)
module P
struct Pt; x::Float64; y::Int; end
struct Row; name::String; v::Union{Missing,Float64}; end
@enum Fruit apple pear
p_println(x) = println(x); p_text(x) = println("x = $x"); p_show(x) = show(stdout, x); p_repr(x) = println(repr(x))
p_prompt(x) = show(IOContext(stdout, :limit => true, :displaysize => (14, 60)), MIME"text/plain"(), x)
p_compact(x) = show(IOContext(stdout, :compact => true), x)
p_join(x) = println(join(x, ", ", " and "))
const VALUES = Any[[1.0, 2.5], ["a"], Union{Missing,Float64}[1.0, missing], [1.0 2.5; 3.0 4.0], Any[1, "a"], (; a = 1, b = [1, 2]), (1, "x", 2.5), "k" => 1, Dict("a" => [1.0]), Set([1]),
    [Pt(1.0, 2)], [Row("a", 1.0)], [(; c0 = 1.0, k = 2)], [apple], Dict{String,Any}("a" => 1), reshape(collect(1.0:8.0), 2, 2, 2), Float32[1.5], Int, 1:3, [[1], [2, 3]]]
typed(io::IO) = (get(io, :compact, false), get(io, :typeinfo, Any), haskey(io, :compact), get(io, :mine, 3), get(io, :mine, "x"))
typed_context(io::IOContext{IOBuffer}) = (get(io, :compact, false), get(io, :typeinfo, Any), haskey(io, :compact), get(io, :mine, 3), get(io, :mine, "x"))
untyped(io::IOContext{IOBuffer}) = get(io, :mine, nothing)
lines(p::String) = (for l in eachline(p); println(l); end; println(readlines(p; keep = true)); open(io -> println(length(collect(eachline(io)))), p))
own(p::String) = println(length(collect(Base.EachLine(open(p); ondone = () -> println("done")))))
end
rep(f, T...) = fully_typed(f, T)
said(r) = first(replace(sprint(show, MIME"text/plain"(), r), r"\s+" => " "), 300)
text() = join((sprint(show, x; context = :compact => c) * sprint(show, MIME"text/plain"(), x) for x in P.VALUES, c in (false, true)), "\n")
const TEXT = text()
for x in P.VALUES, f in (P.p_println, P.p_text, P.p_show, P.p_repr, P.p_prompt, P.p_compact, P.p_join)
    f === P.p_join && !(x isa Union{AbstractArray,Tuple,AbstractSet}) && continue
    r = rep(f, typeof(x)); must("$f at $(typeof(x)): $(said(r))", isfullytyped(r))
end
r = rep(P.typed, IOBuffer); must("properties at an IOBuffer: $(said(r))", isfullytyped(r))
r = rep(P.typed_context, IOContext{IOBuffer}); must("properties of a context: $(said(r))", isfullytyped(r))
r = rep(() -> println(P.typed(stdout)[4] + 1)); must("a property at stdout, an `IO`: $(said(r))", isfullytyped(r))
must("a property read at `nothing` stays untyped", !isfullytyped(rep(io -> println(P.untyped(io) + 1), IOContext{IOBuffer})))
r = rep(P.lines, String); must("the lines of a file: $(said(r))", isfullytyped(r))
r = rep(P.own, String); must("an EachLine that ends in the program's own function: $(said(r))", isfullytyped(r))
for (f, s) in zip(FUNS, BEFORE); t = state(f); must("the session's `$f` is as before", s[1] ⊆ t[1] && s[2] == t[2] && s[3] == t[3] && !any(m -> endswith(string(m.file), "build_io.jl"), methods(f))); end
must("the session's text is as before", text() == TEXT)
must("a session reads a property as it did", Base.infer_return_type(P.typed_context, (IOContext{IOBuffer},)) == Tuple{Any,Any,Bool,Any,Any} && get(IOContext(IOBuffer(), :mine => "text"), :mine, 3) == "text")
isempty(bad) || (foreach(println, bad); println("n273: FAILED"); exit(1))
println("n273: OK")
