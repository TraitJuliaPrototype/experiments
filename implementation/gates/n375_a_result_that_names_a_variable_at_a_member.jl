# project: TraitWorld
# Gate (E-1011, finding 1117; traits §5.10, §10.4): a declared result that names a variable under a set (`box(x::T)::Box{T} where {T<:Equatable}`) is checked at a call whose argument is a
# member with a parameter of its own (`Tagged{E}`): the variable is the member, not the set. By the reviewer's packages (../engrev/cases/member/): they pass, the program is fully typed,
# runs, builds with 0 errors, and the binary prints what the session does.
#     julia --project=<TraitWorld> n375_a_result_that_names_a_variable_at_a_member.jl
using Test
include(joinpath(@__DIR__, "..", "sole", "cases.jl"))
@testset "in a session" begin
    M = load_case("member"); @test M isa Module
    main = program(M, "member"); r = fully_typed(main, (Vector{String},)); show(stdout, MIME"text/plain"(), r); println()
    @test isfullytyped(r) && Base.invokelatest(main, String[]) == 0
end
@testset "built" begin
    dir = mktempdir(); L = normpath(Sys.BINDIR, "..", "lib"); J = joinpath(Sys.BINDIR, Base.julia_exename()); SHARE = normpath(Sys.BINDIR, Base.DATAROOTDIR, "julia")
    driver = first(filter(isfile, [normpath(Sys.BINDIR, "..", "..", d, "juliac-buildscript.jl") for d in ("test/trimming", "contrib/juliac")]))
    write(joinpath(dir, "prog.jl"), case_text("member"), replace(read(joinpath(CASES, "member", "prog.jl"), String), "using C" => "using .C"))
    o = joinpath(dir, "o.a"); b = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -t 1 -J $L/julia/sys.so --startup-file=no --history-file=no --project=$(dirname(Base.active_project())) --output-o $o --output-incremental=no --strip-ir --strip-metadata
        --experimental --trim=safe $driver $dir/prog.jl --output-exe true`); stdout = b, stderr = b)); s = String(take!(b))
    success(p) || println(last(s, 3000))
    @test success(p) && !occursin("Error #", s)
    flags = split(read(`$J --startup-file=no $SHARE/julia-config.jl --ldflags --ldlibs`, String))
    run(`cc -o $dir/exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $(replace.(flags, "'" => "")) -ljulia-internal`)
    @test read(`$dir/exe`, String) == "3\n"
end
println("n375_a_result_that_names_a_variable_at_a_member: OK")
