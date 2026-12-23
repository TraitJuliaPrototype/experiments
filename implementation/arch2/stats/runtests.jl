# Statistics' tests of the piece (test/runtests.jl, the testsets "middle" to "var & std"), on `Main.Statistics`
using Test, Random, LinearAlgebra, SparseArrays, Dates
let src = readlines(joinpath(STD, "Statistics/test/runtests.jl"))
    a = findfirst(==("@testset \"middle\" begin"), src); b = findfirst(startswith("function safe_cov"), src)
    m = Module(:StatTests)
    Core.eval(m, :(using Test, Random, LinearAlgebra, SparseArrays, Dates; using Main.Statistics; const Statistics = Main.Statistics))
    @testset "Statistics core" begin Base.include_string(m, "begin\n" * join(src[a:b-1], "\n") * "\nend", "stat_tests.jl") end
end
