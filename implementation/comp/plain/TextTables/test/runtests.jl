using Test, TextTables
struct Pt; x::Int; y::Int; end
Base.show(io::IO, p::Pt) = print(io, "(", p.x, "|", p.y, ")")
@testset "TextTables" begin
    t = Table("name", "value"; title = "T")
    addrow!(t, "a", 1.0); addrow!(t, "bb", 2.123456789); addrow!(t, Pt(1, 2), nothing)
    @test string(t) == "T\nname   value\n-----  ------\na      1.0\nbb     2.1235\n(1|2)  -"
    @test_throws DimensionMismatch addrow!(t, 1)
    addcolumn!(t, :n, [10, 5, 7])
    @test string(t) == "T\nname   value    n\n-----  ------  --\na      1.0     10\nbb     2.1235   5\n(1|2)  -        7"
    sort!(t, "n"; by = s -> parse(Int, s))
    @test startswith(string(t), "T\nname   value    n\n-----  ------  --\nbb")
    @test_throws ArgumentError sort!(t, "zz")
    @test string(table(Dict("k" => [1.5, 2.0]))) == "key  value\n---  -------\nk    1.5 2.0"
    @test string(table([true, missing]; header = ("i", "x"))) == "i  x\n-  ----\n1  true\n2  -"
    @test string(table([(a = 1, b = "x"), (a = 2, b = "y")]; align = :right)) == "a  b\n-  -\n1  x\n2  y"
    @test sprint(markdown, table([1]; header = ("i", "x"))) == "| i | x |\n|---|---|\n| 1 | 1 |\n"
    @test sprint(csv, addrow!(Table("a,b", "c"), "say \"x\"", 1)) == "\"a,b\",c\n\"say \"\"x\"\"\",1\n"
    @test bar(1, 4; width = 8) == "██" && bar(9, 4) == "█"^20
    r = Report("R")
    section!(r, "one", Pt(3, 4)); section!(r, "two", "text"); section!(r, "bad") do; error("no"); end
    section!(r, "vec", [1, 2])
    @test string(r) == "R\n=\n\n# one\n(3|4)\n\n# two\ntext\n\n# bad\nfailed: no\n\n# vec\n2-element Vector{Int64}:\n 1\n 2\n"
    @test string(Table("a", "b", "c")) == "a  b  c\n-  -  -"
    @test_throws ArgumentError Table("a"; align = :up)
end
