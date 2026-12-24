# G: right programs whose function given to Julia's code answers several types, at concrete types: what `conc` refuses that is right.
G = "export g\n"
c("G:map-nothing", :pass, G * "g(v::Vector{Int})::Vector{Union{Int, Nothing}} = map(x -> x > 1 ? x : nothing, v)", "g([1, 2])")
c("G:filter-coalesce", :pass, G * "g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(x -> coalesce(x > 1, false), v)", "g(Union{Missing, Int}[1, missing])")
c("G:filter-ismissing", :pass, G * "g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(x -> !ismissing(x), v)", "g(Union{Missing, Int}[1, missing])")
c("G:count-bool", :pass, G * "g(v::Vector{Int})::Int = count(x -> x > 1 && iseven(x), v)", "g([1, 2])")
c("G:sum-mixed", :pass, G * "g(v::Vector{Int})::Float64 = Float64(sum(x -> x > 1 ? 1.5 : 1, v))", "g([1, 2])")
c("G:sortby", :pass, G * "g(v::Vector{String})::Vector{String} = sort(v; by = x -> length(x))", "g([\"ab\", \"c\"])")
c("G:sortby-union", :pass, G * "g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? 1.5 : 1)", "g([2, 1])")
c("G:foreach", :pass, G * "g(v::Vector{Int})::Int = (foreach(x -> x > 1 ? 1 : nothing, v); 1)", "g([2, 1])")
c("G:reduce", :pass, G * "g(v::Vector{Int})::Int = reduce((a, b) -> a + b, v)", "g([2, 1])")
c("G:get", :pass, G * "g(d::Dict{Int, Union{Int, Nothing}})::Union{Int, Nothing} = get(() -> nothing, d, 1)", "g(Dict{Int, Union{Int, Nothing}}(2 => 1))")
c("G:any", :pass, G * "g(v::Vector{Int})::Bool = any(x -> x > 1, v)", "g([2, 1])")
c("G:two-elt", :pass, G * "g(v::Vector{Union{Int, Float64}})::Bool = any(x -> x > 1, v)", "g(Union{Int, Float64}[2, 1.0])")
