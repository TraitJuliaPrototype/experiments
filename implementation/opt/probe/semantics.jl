# What the probe's type does: values, equality, order, printing, the traps in Base, the messages.   julia semantics.jl
include("Options.jl"); using .Options, Statistics
show1(x) = replace(sprint(show, MIME"text/plain"(), x; context = :limit => true), r"\s*\n\s*" => " ")
macro t(ex); quote
    r = try show1($(esc(ex))) catch e; "RAISES " * replace(sprint(showerror, e), r"\s*\n\s*" => " | ") end
    println(rpad($(string(ex)), 58), " ", first(r, 420)) end; end
O = Option{Float64}; struct Visit; group::String; hour::Int; conc::Option{Float64}; end
struct P3; a::UInt8; b::Float64; end
v = O[0.5, missing, 2.5, 1.5]; w = Option{String}["low", missing, "high"]
println("# the type"); @t isbitstype(O); @t sizeof(O); @t sizeof(Option{Int8}); @t isbitstype(Option{String}); @t Base.summarysize(w) - Base.summarysize(["low", "high"])
@t O(missing) === O(missing); @t Option{P3}(missing) === Option{P3}(missing); @t Option{Nothing}(nothing); @t Option{Option{Int}}(missing)
println("# written and printed"); @t v; @t w; @t v[1]; @t v[2]; @t "$(v[1]) and $(v[2])"; @t repr(v); @t eval(Meta.parse(repr(v))) == v; @t Visit("low", 1, missing); @t Visit("low", 1, 2); @t push!(copy(v), 3, missing); @t (c = copy(v); c[1] = missing; c)
@t [r.conc for r in [Visit("a", 1, 1.0), Visit("b", 1, missing)]]
println("# equality, hashing, order"); @t v[2] == v[2]; @t v[1] == 0.5; @t v[2] == missing; @t v[2] === missing; @t v .== 0.5; @t w .== "low"; @t v == v; @t hash(v[1]) == hash(0.5); @t unique(O[1, missing, 1, missing]); @t Dict("low" => 1)[w[1]]; @t sortperm(v); @t sort(v); @t isequal(O(NaN), O(NaN)); @t O(NaN) == O(NaN)
@t v[1] < v[3]; @t v .> 1; @t minimum(v); @t maximum(v); @t extrema(v)
println("# a column"); @t coalesce.(v, 0) .> 1; @t coalesce.(v .> 1, false); @t .!ismissing.(v); @t count(ismissing, v); @t sum(skipmissing(v)); @t mean(skipmissing(v)); @t median(skipmissing(v)); @t collect(skipmissing(v)); @t argmax(skipmissing(v)); @t sum(v); @t mean(v); @t map.(log, v); @t map.(x -> 2x, v); @t map.(x -> x > 1, v); @t log.(v); @t 2 .* v; @t v .- 1; @t getindex.(v[[1, 3]]); @t Float64.(v[[1, 3]]); @t v[2][]
println("# the border"); @t convert(Vector{Union{Missing,Float64}}, v); @t convert(Vector{O}, Union{Missing,Float64}[1, missing]); @t convert(Vector{O}, [1.0, 2.0]); @t coalesce.(v, missing); @t convert(Vector{Float64}, v); @t convert(Vector{Float64}, v[[1, 3]])
println("# traps: code that asks by the type or by `===`"); @t any(x -> x === missing, v); @t collect(skipmissing(x for x in v)); @t something(v[2], 1.0); @t Missing <: eltype(v); @t nonmissingtype(eltype(v)); @t v[2] isa Missing; @t isnothing(v[2])
