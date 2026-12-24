# Gate (stage sc2, E-980, finding 758; traits §16): a build holds a struct as the session does, whatever made it. A session at a real
# prompt; the library knows no `@schema` and no other macro that defines a struct.
# - a struct that a macro of the session makes from a value, and one made by `eval`: the program runs with each, and does not
#   run what made it (the value is gone from the session's file by then);
# - made again with other fields: the program has the later one, with what was defined between the two;
# - made by a macro, then typed out, and the other way round;
# - a method of Base's function for a type of the session (`Base.show`) is in the program;
# - refused by name before the build starts: a struct with a constructor of its own made so, a variable, a function made by `eval`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n275_a_struct_without_text.jl
using Test
include("util.jl")
const dir = mktempdir()
write(joinpath(dir, "fields"), "a b")
write(joinpath(dir, "macros.jl"), """
    macro record(name)
        fields = [:(\$(Symbol(f))::Int) for f in split(read("fields", String))]
        esc(:(struct \$name; \$(fields...); end))
    end
    macro counted(name)
        esc(:(struct \$name; a::Int; \$name(a::Int) = new(a + 1); end))
    end
    """)
p = at_prompt(addenv(Cmd(`$(Base.julia_cmd()) --startup-file=no --banner=no --history-file=no --project=$(Base.active_project())`; dir)))
main(body) = enter(p, "main(args::Vector{String}) = (print($body); 0)")
build(; quick = true) = (rm(joinpath(dir, "program"); force = true); enter(p, "make_executable(main, \"program\"; quick = $quick)"))
says() = read(`$(joinpath(dir, "program"))`, String)

@testset "n275: a struct without text" begin
    enter(p, "using TraitWorld")
    enter(p, "include(\"macros.jl\")")
    enter(p, "@record Row")
    enter(p, "total(r::Row) = r.a + r.b")
    enter(p, "Base.show(io::IO, r::Row) = print(io, '<', total(r), '>')")
    write(joinpath(dir, "fields"), "nothing here is read")
    main("Row(1, 2)")
    build(); @test says() == "<3>"
    build(quick = false); @test says() == "<3>"

    # again, with other fields
    write(joinpath(dir, "fields"), "a b c")
    enter(p, "@record Row"); rm(joinpath(dir, "fields"))
    enter(p, "third(r::Row) = r.c")
    main("third(Row(1, 2, 3)), ' ', Row(4, 5, 6)")
    build(); @test says() == "3 Row(4, 5, 6)"             # (`show` was defined for the first `Row`)

    # by `eval`, then typed out, then by a macro
    enter(p, "eval(Expr(:struct, false, :Pair3, Expr(:block, :(x::Int), :(y::Vector{Float64}))))")
    main("sum(Pair3(1, [2.0, 3.0]).y)")
    build(); @test says() == "5.0"
    enter(p, "struct Pair3; z::Int; end")
    main("Pair3(7).z"); build(); @test says() == "7"
    write(joinpath(dir, "fields"), "u v w"); enter(p, "@record Pair3"); rm(joinpath(dir, "fields"))
    main("Pair3(7, 8, 9).w"); build(); @test says() == "9"

    # refused by name
    refused(text) = (out = build(); @test contains(out, text) && !ispath(joinpath(dir, "program")))
    enter(p, "@counted Count"); main("Count(1).a")
    refused("`Count` was defined by `@counted Count` with a constructor of its own")
    enter(p, "scale::Int = 5"); main("scale")
    refused("`scale`, a variable of this session (`scale::Int = 5`): a program takes a constant, `const scale = …`, or an argument")
    enter(p, "@eval \$(Symbol(\"twi\", \"ce\"))(x::Int) = 2x"); main("twice(2)")
    refused("`twice`, a function that no statement of this session writes out")
    leave(p)
end
println("n275_a_struct_without_text: OK")
