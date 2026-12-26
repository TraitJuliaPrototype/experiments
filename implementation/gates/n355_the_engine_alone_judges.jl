# n355 (finding 1021; stage turn; traits §6.8, §14): with the bounds engine on, nothing asks the present check. Its four doors are made to raise; then a module's end, an edit, a definition
# after a checked module's end under a declared signature (rule 10), a proposal of a result (rule 5) and a refusal each give their answer. Fails where rule 10's judge after a definition is
# the present check's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n355_the_engine_alone_judges.jl
if get(ENV, "N355", "") == ""
    p = "@:$(abspath(joinpath(@__DIR__, "..", "ne10", "prefs-on"))):@stdlib"
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, "N355" => "1", "JULIA_LOAD_PATH" => p); stdout, stderr))
    exit(ok ? 0 : 1)
end
using Test, TraitWorld
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
quiet() do
    @eval TraitWorld begin
        _check_methods(ms::Vector{Method}; kw...) = error("the present check: _check_methods")
        check_method(m::Method; kw...) = error("the present check: check_method")
        check_fully_typed(M::Module; kw...) = error("the present check: check_fully_typed")
        _walk_interp(world::UInt) = error("the present check: _walk_interp")
    end
end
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
