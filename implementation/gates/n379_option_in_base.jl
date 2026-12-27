# Gate (E-1013; ../opt/): `Base.Option{T}`, a value that may be missing, as one type: what it holds, how it compares, sorts, prints, and what it refuses with which words.
#     julia n379_option_in_base.jl
using Test
using Base: Option
struct Visit; group::String; hour::Int; conc::Option{Float64}; end
struct Plain; x::Float32; y::Any; end
const O = Option{Float64}
said(f) = try f(); "nothing raised" catch e; sprint(showerror, e) end
v = O[0.5, missing, 2.5, 1.5]
@testset "Option in Base" begin
    @testset "values" begin
        @test !Base.isexported(Base, :Option) && Base.ispublic(Base, :Option) && Base.allocatedinline(O) && sizeof(O) == 16      # (stored in a vector as its bits, as the union is)
        @test O(1.5)[] === 1.5 && O(1) === O(1.0) && Option(1.5) === O(1.5) && ismissing(O(missing)) && !ismissing(O(1.5))
        @test coalesce(v[2], 0) === 0.0 && coalesce(v[1], 0) === 0.5 && coalesce(v[2], O(3)) === O(3) && coalesce(v[2], missing) === missing && coalesce(v[2], O(missing), 4) === 4.0
        @test O.(coalesce.(v, missing)) == v && coalesce.(v, missing) isa Vector{Union{Missing,Float64}} && convert(Vector{O}, Union{Missing,Float64}[1, missing]) == O[1, missing]
        @test all(ismissing, Vector{O}(undef, 100)) && ismissing(Option{String}(missing)) && Option{Option{Int}}(missing) != Option{Option{Int}}(Option{Int}(missing))
        @test map(log, v[2]) === O(missing) && map(x -> x > 1, v[3]) === Option{Bool}(true)
        @test push!(copy(v), 3, missing)[5:6] == O[3, missing]
    end
    @testset "equality is a Bool" begin
        @test (v[2] == v[2]) === true && (v[2] == missing) === true && (missing == v[2]) === true && (v[1] == 0.5) === true && (0.5 == v[1]) === true && (v[2] == 0.5) === false
        @test (v[2] != 0.5) === true && (v[1] != 0.5) === false && (v[1] == 1//2) === true && Option("a") == SubString("ab", 1, 1) && Option(:a) != :b && Option([1]) == [1]
        @test isequal(O(NaN), O(NaN)) && O(NaN) != O(NaN) && hash(v[1]) == hash(0.5) && hash(v[2]) == hash(missing) && Dict("low" => 1)[Option("low")] == 1 && length(unique(v[[1, 2, 1, 2]])) == 2
        @test (v .== 0.5) isa BitVector
        @test isequal(O(NaN), NaN) && isequal(NaN, O(NaN)) && !isequal(O(-0.0), 0.0) && isequal(O(1), 1) && !isequal(O(missing), 1.0) && Dict(NaN => 1)[O(NaN)] == 1
    end
    @testset "the order gives an Option{Bool}" begin
        for f in (<, <=, >, >=), (a, b) in ((v[1], v[3]), (v[1], 1), (1, v[1]), (v[1], v[1]))
            x, y = coalesce(a, missing), coalesce(b, missing)
            @test f(a, b) === Option{Bool}(f(x, y))
            @test f(v[2], b) === f(b, v[2]) === f(v[2], v[2]) === f(v[2], missing) === f(missing, v[1]) === Option{Bool}(missing)
        end
        @test coalesce.(v .> 1, false) == [false, false, true, true] && coalesce.(v .< 1, false) == [true, false, false, false]
        @test isequal(sort(v), O[0.5, 1.5, 2.5, missing]) && sortperm(v; rev = true) == [2, 3, 4, 1] && isless(v[1], v[2]) && !isless(v[2], v[2])
        @test_throws TypeError (v[1] > 1 ? 1 : 2)
    end
    @testset "a column" begin
        s = skipmissing(v)
        @test collect(s) == [0.5, 2.5, 1.5] && eltype(s) === Float64 && sum(s) == 4.5 && argmax(s) == 3 && maximum(s) == 2.5 && s[1] == 0.5 && count(ismissing, v) == 1
        @test sum(skipmissing(reshape(v, 2, 2))) == 4.5 && sum(skipmissing(view(v, 2:3))) == 2.5
        @test_throws MissingException s[2]
    end
    @testset "sorted as the union is" begin
        for m in (0, 1, 3, 50, 2000), T in (Float64, Int, String), r in (false, true)
            u = Union{Missing,T}[i % 4 == 0 ? missing : T === String ? string(i * 7 % 31) : T === Float64 && i % 5 == 0 ? NaN : T(i * 7 % 31) for i in 1:m]
            o = convert(Vector{Option{T}}, u)
            @test isequal(sort(o; rev = r), sort(u; rev = r)) && sortperm(o; rev = r) == sortperm(u; rev = r) && isequal(sort(view(o, 1:2:m); rev = r), sort(view(u, 1:2:m); rev = r))
        end
    end
    @testset "what is refused, and the words" begin
        @test occursin("the value is missing", said(() -> v[2][])) && occursin("coalesce(x, d)", said(() -> v[2][]))
        for f in (() -> v[1] + 1, () -> sum(v), () -> log(v[1]), () -> min(v[1], v[2]), () -> maximum(v))
            @test occursin("no method matching", said(f)) && occursin("Take the value out: `x[]`, `coalesce(x, d)`, `skipmissing(v)`", said(f))
        end
        @test occursin("may not hold `missing` itself", said(() -> Option(missing))) && occursin("may not hold `missing` itself", said(() -> Option{Union{Missing,Int}}(1)))
        @test !occursin("Option", said(() -> "a" + 1))
    end
    @testset "printing" begin
        in(x) = sprint(show, x; context = :module => Base)          # as where `Option` is a visible name
        @test string(v[1]) == "0.5" && string(v[2]) == "missing" && in(v[1]) == "Option(0.5)" && in(v[2]) == "Option{Float64}(missing)" && occursin("Option(0.5)", repr(v[1])) && eval(Meta.parse(repr(v[1]))) === v[1]
        @test in(v) == "Option{Float64}[0.5, missing, 2.5, 1.5]" && eval(Meta.parse(repr(v))) == v
        @test repr(Visit("low", 1, missing)) == "Visit(\"low\", 1, missing)" && repr(Visit("low", 1, 2)) == "Visit(\"low\", 1, 2.0)" && eval(Meta.parse(repr(Visit("low", 1, 2)))) == Visit("low", 1, 2)
        @test repr(Plain(1, 1f0)) == "Plain(1.0f0, 1.0f0)" && occursin("Option(0.5))", repr(Plain(1, v[1])))       # another field is printed as before
    end
end
println("n379_option_in_base: OK")
