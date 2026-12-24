# Gate (stage sc2, E-980, finding 752; traits §14): a call in the program's own code that raises at the types and constants it is given, and
# that can return at others its method takes, is refused, at its line and with the text it raises.
# - refused: a field that a struct lacks, read, set, and two helpers down; a name that a function of a package refuses by a test on types;
#   an argument out of its range; a call that raises on one path of a function that returns on another;
# - not refused: `error("…")`, `throw(e)`, a helper that only raises, a function not yet written, `exit`, a loop for ever, a raise that the
#   function itself catches, code that may raise (`[1, 2][i]`);
# - in a session each raises as before; a build refuses it before it starts.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n278_a_call_that_can_only_raise.jl
using Test, TraitWorld
# a package's function that knows from the types which names there are
module Rows
struct Row{S}; cells::Vector{Any}; end
Base.@assume_effects :foldable none(::Type{S}, n::Symbol) where {S} =
    throw(ArgumentError(string("no column \"", n, "\"; the columns are ", join(fieldnames(S), ", "))))
Base.@constprop :aggressive function Base.getproperty(r::Row{S}, n::Symbol) where {S}
    k = Base.fieldindex(S, n, false)
    k == 0 && none(S, n)
    return getfield(r, :cells)[k]::fieldtype(S, k)
end
end
struct Visit; group::String; hour::Int; end
struct Point; x::Int; y::Int; end
mutable struct Place; x::Int; end
const row = Rows.Row{Visit}(Any["a", 1])
field(p) = p.z
dose() = row.dose
z() = Point(1, 2).z
deep() = field(Point(1, 2)) + 1
set() = (p = Place(1); p.z = 2; p.x)
root() = sqrt(-1.0)
positive(x::Int) = x > 0 ? x : error("not positive: $x")
low() = positive(-1)
path(args::Vector{String}) = isempty(args) ? 0 : Point(1, length(args)).z

only_raises(x) = error("no $x")
unwritten() = error("todo")
usage(; code = 1) = (println("usage: …"); exit(code))
finish(code) = code == 0 ? "ok" : exit(code)
serve(; once = false) = (while true; sleep(0.1); once && break; end; 1)
stay = [() -> error("no"), () -> throw(ArgumentError("no")), () -> only_raises(1), () -> unwritten(), () -> usage(), () -> finish(2), () -> serve(),
        () -> (try Point(1, 2).z catch; 0 end), () -> [1, 2][3], () -> parse(Int, "x"), () -> row.hour, () -> (@assert 1 > 2; 1)]

text(e) = first(split(sprint(showerror, e), '\n'))
raised(f, xs...) = try f(xs...); "" catch e; text(e) end
refused(f, types = ()) = (r = fully_typed(f, types); isfullytyped(r) ? "" : sprint(show, MIME"text/plain"(), r))
line(f) = only(methods(f)).line
@testset "n278: a call that can only raise" begin
    for f in (dose, z, set, root)
        said = refused(f)
        @test contains(said, "$(basename(@__FILE__)):$(line(f))") && contains(said, raised(f)) && raised(f) != ""
    end
    # (a text that only the run knows: the exception, and where it is raised)
    @test contains(refused(low), "`positive(-1)` raises ErrorException, at ") && contains(refused(low), ":$(line(positive))\n") || (println(refused(low)); false)
    @test raised(dose) == "ArgumentError: no column \"dose\"; the columns are group, hour"
    @test contains(refused(deep), ":$(line(field))") && contains(refused(deep), "has no field `z`") || (println(refused(deep)); false)
    @test contains(refused(path, (Vector{String},)), ":$(line(path))") && path(String[]) == 0
    @test all(f -> refused(f) == "", stay)
    e = try make_executable(path, tempname()) catch e; e end
    @test e isa TraitWorld.BuildError && contains(sprint(showerror, e), "has no field `z`") || (showerror(stdout, e); false)
end
println("n278_a_call_that_can_only_raise: OK")
