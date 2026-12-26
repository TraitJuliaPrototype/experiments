# one case of gate n231, in a process of its own: n231.jl <a change's name>. The packages GA and GB come from their images.
using TraitWorld
ARGS[1] == "edit" || @eval using GA, GB      # (from their images)
const B = TraitWorld.Bounds
inner(e) = e isa LoadError ? inner(e.error) : e
const N = Ref(0)
function down(call)     # does a checked module that makes the call pass?
    M = string("D", N[] += 1)
    try include_string(Main, "module $M\nusing TraitWorld, GA, GB\n@enforce_fully_typed @trait_module\nexport d\nd(x::Int)::Int = x > 9 ? $call : 1\nend\n"); true
    catch e; e = inner(e); e isa TraitWorld.PackageCheckError || rethrow(); println("    ", first(replace(sprint(showerror, e), r"\s+" => " "), 300)); false end
end
const CHANGE = Dict("none" => "", "kw" => "@eval GA helper(k::Int) = \"s\"", "map" => "@eval GA step1(x::Int) = \"s\"", "in" => "@eval GA same(a::Int, b::Int) = \"s\"", "opt" => "@eval GB up(k::Int) = \"s\"")
c = ARGS[1]
if c == "edit"      # a keyword method written after its module's end
    include_string(Main, "module ED\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\ng(k::Int)::Int = k\nf(x::Int; k::Int = 1)::Int = g(k)\nend\n")
    edit(s) = try include_string(Main, "@eval ED $s"); true catch e; e = inner(e); println("    ", first(replace(sprint(showerror, e), r"\s+" => " "), 300)); false end
    good = edit("f(x::Int; k::Int = 2)::Int = g(k) + 1"); bad = edit("f(x::Int; k::Union{Int,String} = 1)::Int = g(k)")
    println(good && !bad ? "right" : "WRONG: a right edit $(good ? "passes" : "is refused"), a wrong one $(bad ? "passes" : "is refused")")
else
    include_string(Main, CHANGE[c])
    ways = ["kw" => "viakw(x)", "map" => "viamap(x)", "in" => "viain(x)", "opt" => "opt(x; k = 3)"]
    for (w, call) in (c == "none" ? ways : filter(p -> p[1] == c, ways))
        got = Base.invokelatest(down, call); println(got === (c == "none") ? "right" : "WRONG", " ", w, got ? " passes" : " is refused")
    end
    c == "none" && (n = count(P -> P in Base.loaded_modules_order, keys(B.KEPT));      # (beside them, since E-997, the modules this session checked)
        println(B.RECHECKED[] == 0 && n == 2 ? "right" : "WRONG", " packages checked again: ", B.RECHECKED[], " of ", n))
end
