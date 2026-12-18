# The Opus review of FT-A3 (a): a small package in a fully typed mode (warn), so that its code carries records into
# its image (the design's §2.5: "a test before step (d): an image of a small package, a record on an instance whose
# trees are discarded, loaded and read").
module RecPkg
Base.Experimental.@compiler_options fully_typed=warn
const sink = Ref{Any}(nothing)
f(v::Vector{Any}) = (sink[] = v[1]; abs(v[1]))          # abs at Any: left to dispatch
g(x::Int) = x + 1
h(v::Vector{Int}) = sum(v) + g(v[1])
@inline pick(k::Int, v::Vector{Any}) = k == 1 ? (v[2]::Float64) : Float64(v[1] + 1)
cp(v::Vector{Any}) = pick(1, v)                       # read at its constant's frame
splatv(v::Vector{Int}) = +(v...)                      # a splat of unknown length
big(v::Vector{Float64}) = string(sum(v)) * join(string.(v), ",")
precompile(f, (Vector{Any},)); precompile(h, (Vector{Int},)); precompile(cp, (Vector{Any},))
precompile(splatv, (Vector{Int},)); precompile(big, (Vector{Float64},))
end
