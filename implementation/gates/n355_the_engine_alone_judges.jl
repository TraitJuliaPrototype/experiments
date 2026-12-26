# n355 (finding 1021; stage turn; traits §6.8, §14): one check judges. A module's end, an edit, a definition after a checked module's end under a declared signature (rule 10), a proposal of
# a result (rule 5) and a refusal each give their answer.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n355_the_engine_alone_judges.jl
using Test, TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
run_(src) = try quiet(() -> include_string(Main, src)); nothing catch e; unwrap(e) end
mod(n, body, opts = "@enforce_fully_typed @trait_module") = run_("module $n\nusing TraitWorld\n$opts\n$body\nend")
@testset "a module's end" begin
    @test mod(:Good, "public f, conv\nfunction conv end\n@declare conv(::Type{T}, x)::T where {T}\n(f(v::Vector{T})::Vector{T}) where {T} = v\nstruct Own end\nconv(::Type{T}, x::Own) where {T} = error(\"no\")") === nothing
    e = mod(:Bad, "public f\nf(v::Vector{T}) where {T} = v[1] + 1")
    @test e isa TraitWorld.PackageCheckError
    e = mod(:NoResult, "public f\nf(v::Vector{T}) where {T} = v")              # (rule 5: the proposal is the engine's result)
    @test e isa TraitWorld.PackageCheckError && occursin("::Vector{T}", sprint(showerror, e))
end
@testset "a definition after it" begin
    logs = first(Test.collect_test_logs(() -> include_string(Main, "struct Mine end; Good.conv(::Type{T}, ::Mine) where {T} = 1")))      # (a module in no mode: reported)
    @test any(l -> occursin("conv", string(l.message)) && occursin("declare", string(l.message)), logs)
    @test mod(:User, "import ..Good\nstruct Mine end\nGood.conv(::Type{T}, ::Mine) where {T} = 1") isa Exception
    @test run_("struct Mine2 end; Good.conv(::Type{T}, ::Mine2) where {T} = error(\"none\")") === nothing
    @test run_("Good.eval(:(g(v::Vector{T}) where {T} = v[1] + 1)); Good.eval(:(f(v::Vector{T}, i::Int) where {T} = v[i] + 1))") isa Exception
    @test run_("struct K1; x::Int; end; Base.isless(a::K1, b::K1)::Bool = a.x < b.x") === nothing
end
println("n355_the_engine_alone_judges: OK")
