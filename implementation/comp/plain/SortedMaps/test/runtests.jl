using Test, SortedMaps
@testset "SortedMaps" begin
    m = SortedMap("b" => 2, "a" => 1, "c" => 3)
    @test collect(m) == ["a" => 1, "b" => 2, "c" => 3] && length(m) == 3 && keys(m) == ["a", "b", "c"]
    @test m["b"] == 2 && haskey(m, "a") && !haskey(m, "z") && get(m, "z", 0) == 0 && get(m, "a", nothing) == 1
    @test_throws KeyError m["z"]
    m["aa"] = 7; m["b"] = 20
    @test keys(m) == ["a", "aa", "b", "c"] && values(m) == [1, 7, 20, 3]
    @test pop!(m, "aa") == 7 && !haskey(m, "aa") && delete!(m, "zz") === m
    @test get!(m, "d", 4) == 4 && get!(() -> 9, m, "d") == 4 && last(m) == ("d" => 4) && first(m) == ("a" => 1)
    @test m == Dict("a" => 1, "b" => 20, "c" => 3, "d" => 4)
    t = SortedMap([1.0 => 'x', 3.0 => 'z', 2.0 => 'y'])
    @test floorkey(t, 2.5) == 2.0 && floorkey(t, 0.5) === nothing && ceilkey(t, 2.5) == 3.0 && ceilkey(t, 9) === nothing
    @test collect(between(t, 1.5, 3.0)) == [2.0 => 'y', 3.0 => 'z'] && isempty(between(t, 5, 6))
    s = mapvalues(v -> v / 2, m)
    @test s["b"] === 10.0 && typeof(s) == SortedMap{String,Float64}
    @test filter!(kv -> kv.second > 3, copy(m)) == Dict("b" => 20, "d" => 4) && length(m) == 4
    @test mergewith!(+, copy(m), Dict("a" => 10, "q" => 1))["a"] == 11 && merge!(copy(m), Dict("a" => 10))["a"] == 10
    g = groupby(length, ["one", "two", "three", "four"])
    @test g[3] == ["one", "two"] && keys(g) == [3, 4, 5]
    @test countmap([2, 1, 2]) == Dict(1 => 1, 2 => 2) && countmap("hello")['l'] == 2
    @test sum(values(m)) == 28 && maximum(kv -> kv.second, m) == 20 && sort(collect(m); by = last)[1] == ("a" => 1)
    @test sprint(show, countmap([2, 1])) == "SortedMap(1 => 1, 2 => 1)"
    @test sprint(show, MIME"text/plain"(), SortedMap("b" => 2, "aaa" => 1)) == "SortedMap of 2 entries\n  aaa => 1\n  b   => 2"
end
