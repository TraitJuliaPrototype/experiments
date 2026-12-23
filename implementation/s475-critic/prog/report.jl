# E-905 (c): the condition of the named-part report (prog/named_parts.jl) over the shapes of E-903.
#     julia report.jl            on the stage's build (`fix`)
include(joinpath(@__DIR__, "named_parts.jl"))

# the shapes of E-903, as shapes.jl leaves them: every membership made
redirect_stdout(devnull) do; redirect_stderr(devnull) do; include(joinpath(@__DIR__, "shapes.jl")); end; end
const EXPECT = [
    :f1 => true, :f1b => true, :f1c => true, :f1d => false, :f1e => false, :g2 => true, :h3 => true, :k4 => true,
    :n5 => false, :n5b => true, :n5c => false, :n5d => false, :a6 => true, :a6b => false, :a6c => true,
    :v7 => true, :w7 => true, :p7 => true, :t7 => true, :q8 => false]
bad = 0
for (name, want) in EXPECT
    hs = hidden_parts(getfield(Main, name))
    ok = isempty(hs) != want; global bad += !ok
    println(rpad(name, 5), rpad(isempty(hs) ? "no report" : "report", 10), ok ? "as expected" : "NOT AS EXPECTED")
    foreach(h -> println("        ", h), hs)
end

# at a membership: nothing to report while the type is no member; the report when it joins
struct Sq end
h9(::Shape) = :shape; h9(::Union{Sq,Shape}) = :union
println("h9, Sq no member of Shape: ", isempty(hidden_parts(h9)) ? "no report" : "report", "; h9(Sq()) = ", h9(Sq()))
@implement Shape Sq
hs = hidden_parts(h9)
println("h9, Sq in Shape: ", isempty(hs) ? "no report" : "report", "; h9(Sq()) = ", h9(Sq())); foreach(h -> println("        ", h), hs)

# beyond the shapes: what the condition leaves out, and why the closed arms are taken together
z1(::AV) = :av; z1(::Union{A1,Core.All{AV,PP}}) = :union          # an arm that is an intersection: no trait arm, no twin
z1b(::AV) = :av; z1b(::Core.All{AV,PP}) = :all
println("z1(V1()) = ", z1(V1()), ", beside it the intersection alone: z1b(V1()) = ", z1b(V1()), "; ", isempty(hidden_parts(z1)) ? "no report" : "report")
z2(::Union{Int,Float64}) = :closed_union; z2(::Union{Int,Float64,Shape}) = :union   # the other method is the twin itself
println("z2(1) = ", z2(1), "; ", isempty(hidden_parts(z2)) ? "no report" : "report")
println("rows not as expected: ", bad)
