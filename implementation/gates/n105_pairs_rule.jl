# project: TraitWorld
# Gate (W-192 FT-A1; traits §12.1): the rule on pairs. A declaration makes a pair (member, set) for the set written, for
# each set it joins at the instance it names, and, for a trait declared a member, for each of the trait's members by its
# entries (a subtrait's member, a family, a closed abstract type); a pair other than the one written is declared by the
# owner of one side or holds already by a declaration in the declarer's dependency closure. The cases of the Opus review
# of FT-A1 (probes Q2, Q3): each such pair is told (a warning, or `PirateError` under strict mode where code compiled by
# facts would change), and code compiled by facts does not change under strict mode; a pair at another instance only is
# not asked; a pair that holds by a module outside the declarer's closure is a pirate's.
#     julia --project=<TraitWorld> n105_pairs_rule.jl
using TraitWorld, Logging, Test
latest(f, args...) = Base.invokelatest(f, args...)
function declare(mod, ex)
    lg = Test.TestLogger(); err = nothing
    with_logger(lg) do
        try
            Core.eval(mod, ex)
        catch e
            while e isa LoadError; e = e.error; end
            err = e
        end
    end
    return err, lg.logs
end
# H1: PY owns Y and Y2 <: Y and gives them a member it may declare; then declares Y a member of PX's X
function h1(case::String, strict::Bool)
    sfx = case * (strict ? "S" : "D")
    T = case == "family" ? "Vector{Int}" : case == "abstract" ? "Float64" : "Int"
    val = case == "family" ? [1] : case == "abstract" ? 1.0 : 1
    setup = case == "sub" ? "@implement Y2 Int" : case == "family" ? "@implement Y Vector{T} where {T}" :
            case == "abstract" ? "@implement Y AbstractFloat" : "@implement Y Int"
    include_string(Main, """
    module PX$sfx; using TraitWorld; @trait X; d(::X) = :x; d(::Any) = 0; end
    module PC$sfx; using TraitWorld; import ..PX$sfx; @trait_module; caller(x::$T) = PX$sfx.d(x); end
    module PY$sfx; using TraitWorld; import ..PX$sfx; @trait Y; @trait Y2 <: Y; $setup; end
    """)
    PC = getfield(Main, Symbol("PC", sfx)); PY = getfield(Main, Symbol("PY", sfx))
    @test latest(PC.caller, val) === 0
    strict && TraitWorld.strict!(true)
    err, logs = declare(PY, Meta.parse("@implement PX$sfx.X Y"))
    strict && TraitWorld.strict!(false)
    told = err !== nothing || !isempty(logs)
    @test told
    strict && @test err isa PirateError
    strict && @test latest(PC.caller, val) === 0
    return nothing
end
@testset "H1, a trait declared a member: $case, strict $strict" for case in ("cand", "sub", "family", "abstract"), strict in (false, true)
    h1(case, strict)
end
# H2: PA owns OldI{K}, `@implement OldI{:b} Int8`; PB owns NI{K} <: OldI{K} and declares `@implement NI{:a} Int8`
@testset "H2, at the instance" begin
    include_string(Main, """
    module PA2; using TraitWorld; @trait OldI{K} begin; @input K; end; d(::OldI{:a}) = :a; d(::Any) = 0; @implement OldI{:b} Int8; end
    module PC2; using TraitWorld; import ..PA2; @trait_module; caller(x::Int8) = PA2.d(x); end
    module PB2; using TraitWorld; import ..PA2; @trait NI{K} <: PA2.OldI{K} begin; @input K; end; end
    module PN2; using TraitWorld; import ..PA2; @trait NN{K} begin; @input K; end; @implement PA2.OldI{:a} NN{:x}; end
    """)
    @test latest(Main.PC2.caller, Int8(1)) === 0
    TraitWorld.strict!(true)
    err, logs = declare(Main.PB2, :(@implement NI{:a} Int8))
    TraitWorld.strict!(false)
    @test err isa PirateError
    @test latest(Main.PC2.caller, Int8(1)) === 0
    @test isempty(TraitWorld._pirate_joined_pairs(Main.PB2, Main.PB2.NI{:b}, Int8))      # holds already, by PA2
    # a set joined at another instance only is not asked
    err, logs = declare(Main.PN2, :(@implement NN{:y} Int64))
    @test err === nothing && isempty(logs)
end
# H3: the pair holds already only by a declaration in the declarer's dependency closure
@testset "H3, holding by the dependency closure" begin
    include_string(Main, """
    module PA3; using TraitWorld; @trait OldY; end
    module PB3; using TraitWorld; import ..PA3; @trait N <: PA3.OldY; end
    module PT3; using TraitWorld; import ..PA3; @trait N3 <: PA3.OldY; end
    """)
    err, logs = declare(Main.PA3, :(@implement OldY Int16))         # the set's owner, a dependency of PB3
    err, logs = declare(Main.PB3, :(@implement N Int16))
    @test err === nothing && isempty(logs)                         # holds already, by PA3
    err, logs = declare(Main.PT3, :(@implement N3 UInt16))         # a pirate's (warned): PT3 is no dependency of PB3
    @test !isempty(logs)
    err, logs = declare(Main.PB3, :(@implement N UInt16))
    @test !isempty(logs) && occursin("UInt16 a member of Main.PA3.OldY", string(logs[1].message))
    @test Main.PA3 in TraitWorld._dep_closure(Main.PB3) && !(Main.PT3 in TraitWorld._dep_closure(Main.PB3))
end
# M1: under strict mode the warning for a pirate's pair that is followed names the pair
@testset "M1, the warning names its pair" begin
    include_string(Main, """
    module PA4; using TraitWorld; @trait OldY; end
    module PB4; using TraitWorld; import ..PA4; @trait N <: PA4.OldY; end
    """)
    TraitWorld.strict!(true)
    err, logs = declare(Main.PB4, :(@implement N Int32))
    TraitWorld.strict!(false)
    @test err === nothing && !isempty(logs)
    @test occursin("Int32 a member of Main.PA4.OldY", string(logs[1].message))
end
println("n105_pairs_rule: OK")
