using Test, RingBuffers
@testset "RingBuffers" begin
    rb = RingBuffer{Int}(3)
    @test isempty(rb) && capacity(rb) == 3 && !isfull(rb)
    push!(rb, 1); push!(rb, 2); push!(rb, 3); push!(rb, 4)
    @test rb == [2, 3, 4] && isfull(rb) && length(rb) == 3 && rb[end] == 4 && sum(rb) == 9
    @test pop!(rb) == 4 && popfirst!(rb) == 2 && rb == [3]
    pushfirst!(rb, 9); @test rb == [9, 3]
    rb[2] = 5; @test collect(rb) == [9, 5]
    append!(rb, 6:8); @test rb == [6, 7, 8] && [x^2 for x in rb] == [36, 49, 64] && map(x -> x + 0.5, rb) == [6.5, 7.5, 8.5]
    pushfirst!(rb, 0); @test rb == [0, 6, 7]
    @test (rb .+ 1) == [1, 7, 8] && maximum(rb) == 7 && 6 in rb && findfirst(==(7), rb) == 3
    c = copy(rb); push!(c, 1); @test rb == [0, 6, 7] && c == [6, 7, 1]
    seen = Int[]; foreach(x -> push!(seen, x), c); @test seen == [6, 7, 1]
    @test_throws BoundsError rb[4]
    @test_throws ArgumentError pop!(empty!(rb))
    @test_throws ArgumentError RingBuffer{Int}(0)
    @test RingBuffer(["a", "b", "c"]; capacity = 2) == ["b", "c"]
    @test rolling(sum, 1:5, 2) == [3, 5, 7, 9] && rolling(maximum, [3, 1, 2], 2; partial = true) == [3, 3, 2]
    @test rolling(w -> w[end] - w[1], [1.0, 4.0, 9.0], 2) == [3.0, 5.0]
    @test sprint(show, c) == "RingBuffer(6, 7, 1; capacity = 3)"
    @test sprint(show, MIME"text/plain"(), c) == "3 of 3 items\n 1: 6\n 2: 7\n 3: 1"
end
