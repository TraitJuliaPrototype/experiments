# cases.jl <programs file> [<shard> <of>]: small packages, each a few methods: what the check says, and what the run gives. A program the check refuses is run from a module with no check.
#   A=open tools-local/onnode.sh -c 4 -- bash one.sh cases.jl p1.txt
# A file holds programs: `## <name>` [`| right` or `| wrong`: what the author thinks], the methods, and lines `#> <a call>` in the package, `#+ <code>` for a second package loaded after.
using TraitWorld
const PRE = """
struct M end
struct S end
struct N; n::Int; end
struct O; n::Int; end
struct Vec{T}; a::T; b::T; end
@trait X begin
 op(x::X)::M
end
@trait Y begin
 oy(y::Y)::M
end
op(x::M)::M = x
op(x::S)::M = M()
op(x::N)::M = M()
oy(y::M)::M = y
oy(y::O)::M = M()
@implement X M
@implement X S
@implement X N
@implement Y M
@implement Y O
function same(x::T, y::T)::M where {T}; M(); end
only(x::Int)::M = M()
pick(x::X, y::X, i::Int)::X = i == 1 ? x : y
"""
flat(e, n) = (while e isa LoadError; e = e.error; end; first(replace(sprint(showerror, e), r"\s+" => " "), n))
kind(e) = (while e isa LoadError || e isa CapturedException; e = e isa LoadError ? e.error : e.ex; end;
           e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? "AMBIGUOUS" : "METHOD") : e isa TypeError ? "TYPE" : string(nameof(typeof(e))))
function load(n, head, body)
    try return include_string(Main, "module $n\nusing TraitWorld\n$head\nexport f, X, Y, op, oy, M, S, N, O, Vec\n$PRE$body\nend", "$n.jl"), ""
    catch e; return nothing, flat(e, 700) end
end
function main(file, sh, of)
    for (i, t) in enumerate(split(read(file, String), r"^## "m)[2:end])
        i % of == sh || continue
        name, rest = split(t, '\n'; limit = 2)
        ls = split(rest, '\n'); calls = [l[4:end] for l in ls if startswith(l, "#> ")]; after = join([l[4:end] for l in ls if startswith(l, "#+ ")], '\n')
        body = join([l for l in ls if !startswith(l, "#> ") && !startswith(l, "#+ ")], '\n')
        P, why = load("P$i", "@enforce_fully_typed @trait_module", body); passed = P !== nothing
        P === nothing && ((P, no) = load("Q$i", "@trait_module bounded = false", body))
        println("## ", name, "\n   check: ", passed ? "PASSES" : "refused: " * why)
        if P === nothing; println("   not loaded without the check: ", first(no, 300)); continue; end
        bad = false
        if !isempty(after)
            try include_string(Main, "module A$i\nusing TraitWorld\nimport ..$(nameof(P)) as P\nimport ..$(nameof(P)): f, X, Y, op, oy, M, S, N, O, Vec\n$after\nend", "A$i.jl"); Core.eval(P, :(const After = $(getfield(Main, Symbol("A", i))))) catch e; println("   the second package: ", flat(e, 300)) end
        end
        for c in calls
            r = try v = Base.invokelatest(include_string, P, String(c)); "gives " * first(replace(Base.invokelatest(repr, v), "Main.$(nameof(P))." => ""), 120)
                catch e; k = kind(e); k in ("AMBIGUOUS", "METHOD", "TYPE") && (bad = true); "RAISES $k: " * flat(e, 200) end
            println("   ", c, "  ", r)
        end
        println("   = ", passed ? (bad ? "WRONG PASS" : "ok") : (bad ? "refused, rightly" : "REFUSED, RUNS"))
    end
end
main(ARGS[1], length(ARGS) > 2 ? parse(Int, ARGS[2]) : 0, length(ARGS) > 2 ? parse(Int, ARGS[3]) : 1)
