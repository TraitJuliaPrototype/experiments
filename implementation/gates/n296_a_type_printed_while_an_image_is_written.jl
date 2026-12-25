# Gate (stage whole, E-986, finding 904; traits §14, §16): `string(typeof(x))` is code a build compiles, by its own methods for the printing of a type. A
# process that writes an image does not read those methods, so its closed check has no answer there: it refuses nothing in them.
# - P1 is checked, prints the type of a cell, and runs that in its own precompile: no warning that a build refuses it;
# - P2, checked, adds a member of P1's trait: the second net (rule 19) reads P1's code at it and refuses nothing;
# - in a session, `fully_typed` of the entry at P2's member holds;
# - control: P3's cells print by code of P3's own that no build resolves, below Julia's `summary`: the second net names it.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n296_a_type_printed_while_an_image_is_written.jl
using Test, TraitWorld
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    haskey(ENV, "PAIRS_ENGINE") && (println("FAIL, no engine"); exit(1))
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"), "PAIRS_ENGINE" => "1")
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...); stdout, stderr)) ? 0 : 1)
end
const ROOT = mktempdir()
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
id(n) = "00000000-0000-4000-8000-0000000000" * n
function package(name, deps, src)
    mkpath(joinpath(ROOT, name, "src"))
    write(joinpath(ROOT, name, "Project.toml"), "name = \"$name\"\nuuid = \"$(id("0" * name[2:2]))\"\n[deps]\n" * join(("$d = \"$(d == "TraitWorld" ? TWU : id("0" * d[2:2]))\"" for d in deps), "\n") * "\n")
    write(joinpath(ROOT, name, "src", "$name.jl"), "module $name\n$src\nend\n")
end
package("P4", String[], "text(x) = summary(x)")
package("P1", ["TraitWorld", "P4"], """
using TraitWorld, P4
@enforce_fully_typed @trait_module
export Col, named, shown
\"A column.\"
@trait Col{T} begin
    cellat(c::Self, i::Int)::T
end
cellat(v::Vector{Int}, i::Int)::Int = v[i]
@implement Col{Int} Vector{Int}
named(c::Col)::String = (x = cellat(c, 1); string("a column of ", string(typeof(x))))
shown(c::Col)::String = (x = cellat(c, 1); @assume P4.text(x)::String)
const RAN = named([1])""")
package("P2", ["TraitWorld", "P1"], """
using TraitWorld, P1
@enforce_fully_typed @trait_module
export Words
struct Words; a::Vector{String}; end
P1.cellat(w::Words, i::Int)::String = w.a[i]
@implement Col{String} Words""")
package("P3", ["TraitWorld", "P1"], """
using TraitWorld, P1
@trait_module
export Tags
struct Tag; a::Ref{Any}; end
Base.summary(io::IO, t::Tag) = (print(io, t.a[](1)::Int); nothing)
struct Tags; a::Vector{Tag}; end
P1.cellat(w::Tags, i::Int)::Tag = w.a[i]
@implement Col{Tag} Tags""")
jl(code) = (out = IOBuffer(); ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e $code`,
    "JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":", ROOT, ":@stdlib"), "JULIA_DEPOT_PATH" => string(joinpath(ROOT, "depot"), ":", join(DEPOT_PATH, ":"))); stdout = out, stderr = out)); (ok, String(take!(out))))
image(p) = jl("Base.compilecache(Base.identify_package(\"$p\"))")
for p in ("P1", "P2")
    ok, out = image(p); println("--- $p ---\n", first(out, 1500))
    @test ok && !contains(out, "refuses") && !contains(out, "second net")
end
ok, out = jl("using TraitWorld, P1, P2; r = fully_typed(named, (Words,)); println(all(M -> all(v -> v.verdict === :pass, check_bounds(M).verdicts), (P1, P2)), \" \", isfullytyped(r), \" \", named(Words([\"a\"])))")
println(out); @test ok && contains(out, "true true a column of String")
ok, out = image("P3"); println("--- P3 ---\n", first(out, 2500)); @test ok && contains(out, "the second net (rule 19)") && contains(out, "shown(::Tags)")
println("n296_a_type_printed_while_an_image_is_written: OK")
