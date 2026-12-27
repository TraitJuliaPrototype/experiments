# Gate (stage sch, E-972; traits §14, facts §8): a table's type carries its schema, so code that reads a file by a struct
# is fully typed, and a second schema compiles accessors only.
# - types: `TraitCSV.parse(text, S)`, a column, a row, iteration, a mask's rows; `dropmissing`'s and `select`'s results
#   follow from the schema by a rule on types (`TraitTables.Schemas`, a plain module: in a trait module a run-time site
#   would switch its `:foldable` off);
# - fully typed: a program's function from the text to a number, over a schema with a missing cell;
# - instances: a second schema adds none to the reader's and the table's loops;
# - control: the same function over a table that states no schema is not fully typed.
# One process in W-134's demo environment (w134/env_demo, for TraitCSV and TraitTables), its library replaced by this gate's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n264_a_table_carries_its_schema.jl
using Test
if get(ENV, "N264_CHILD", "") != "1"
    U = normpath(joinpath(@__DIR__, ".."))
    WS = normpath(joinpath(U, "..", ".."))   # where the environment's relative paths lead from here
    R = normpath(get(ENV, "TW_ROOT", WS))    # the workspace: TW_ROOT (tools/oracles/oracles.sh sets it), else from this path
    lib = dirname(Base.active_project())
    env = mktempdir()
    run(`python3 $(joinpath(U, "w159", "mkenv.py")) $(joinpath(U, "w134", "env_demo")) $env $WS=$R $(joinpath(WS, "TraitWorld"))=$lib`)
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$env $(@__FILE__)`, "N264_CHILD" => "1");
                          stdout = stdout, stderr = stderr))
    @test ok
    ok && println("n264_a_table_carries_its_schema: OK")
    exit(ok ? 0 : 1)
end

using TraitWorld, TraitCSV, TraitTables
struct Visit; group::String; hour::Int; conc::Option{Float64}; end
struct Sample; x::Option{Float64}; site::String; n::Int; end
const VISITS = "group,hour,conc\nlow,1,2.5\nhigh,2,\nlow,3,1.5\n"
const Clean = @NamedTuple{group::String, hour::Int, conc::Float64}
inferred(f, Ts...) = only(Base.return_types(f, Ts))

@testset "n264: types" begin
    @test inferred(s -> TraitCSV.parse(s, Visit), String) === Table{Visit}
    @test inferred(t -> t.conc, Table{Visit}) === Vector{Option{Float64}}
    @test inferred(t -> t[1], Table{Visit}) === Visit && inferred(t -> [v.hour for v in t], Table{Visit}) === Vector{Int}
    @test inferred(t -> t[t.group .== "low", :], Table{Visit}) === Table{Visit}
    @test inferred(t -> dropmissing(t, :conc), Table{Visit}) === Table{Clean}
    @test inferred(t -> dropmissing(t), Table{Visit}) === Table{Clean}
    @test inferred(t -> dropmissing(t, :conc).conc, Table{Visit}) === Vector{Float64}
    @test inferred(t -> select(t, :conc, :group), Table{Visit}) === Table{@NamedTuple{conc::Option{Float64}, group::String}}
end

program(text::String) = lowsum(dropmissing(TraitCSV.parse(text, Visit), :conc))
lowsum(d) = sum(d[d.group .== "low", :].conc)
unstated(text::String) = lowsum(dropmissing(TraitCSV.parse(text), :conc))
@testset "n264: fully typed" begin
    r = fully_typed(program, (String,))
    @test isfullytyped(r)
    isfullytyped(r) || show(stdout, MIME"text/plain"(), r)
    @test !isfullytyped(fully_typed(unstated, (String,)))                    # control
    @test program(VISITS) == unstated(VISITS) == 4.0
    # a table made in the program, without a schema: what is made of its columns with gaps keeps to their types
    gaps() = (t = TraitTables.TableCore.emptytable(); addcolumn!(t, "x", Option{Float64}[0.5, missing]); addcolumn!(t, "s", ["a", "b"]); t)
    for f in (t -> length(describe(t)), t -> length(floats(t, "x"; skipmissing = true)), t -> length(describe(dropmissing(t))))
        @test isfullytyped(fully_typed((args::Vector{String}) -> f(gaps()), (Vector{String},)))
    end
end

"Each instance of a loop there is."
function instances()
    C, T = TraitCSV.CSVCore, TraitTables.TableCore
    loops = (C.scan, C.readschema, C.fillcolumn, C.addfield!, C.parsecell!, T.takerows, T.takecomplete, T.take, T.values, T.addpresent!, T.markmissing!,
             T.pick, T.describe, T.summarize, T.numsummary, T.othersummary, T.sortperm_col, T.cellstring, T.celltypetext, TraitTables._show)
    return Set(mi for f in loops for m in methods(f) for mi in Base.specializations(m) if mi !== nothing)
end
function use(text, ::Type{S}, num, str) where {S}
    t = TraitCSV.parse(text, S)
    d = dropmissing(t, num)
    d[d[str] .== "low", :]; t[1]; collect(t); describe(t); sprint(show, MIME"text/plain"(), sortby(t, num)); select(d, num)
    return length(d)
end
@testset "n264: a second schema compiles accessors only" begin
    @test use(VISITS, Visit, :conc, :group) == 2
    before = instances()
    @test use("n,site,x\n1,low,2.5\n2,b,\n", Sample, :x, :site) == 1
    @test isempty(setdiff(instances(), before))
end
