# A `Vector{Option{Float64}}` handed to plain packages on plain Julia: what works, what raises and with which message, what is silently another.   julia plain.jl
include("Options.jl"); using .Options, Statistics, DataFrames, CairoMakie, CSV
one(s) = first(replace(s, r"\s*\n\s*" => " | "), 700)
macro t(ex); quote
    r = try one(sprint(show, MIME"text/plain"(), $(esc(ex)); context = :limit => true)) catch e; "RAISES " * one(sprint(showerror, e)) end
    println(rpad($(string(ex)), 62), " ", r); flush(stdout) end; end
v = Option{Float64}[0.5, missing, 2.5, 1.5]; h = [1, 2, 3, 4]; u = convert(Vector{Union{Missing,Float64}}, v); fig(x) = "a figure"
println("# Statistics"); @t mean(v); @t std(v); @t median(v); @t cor(h, v); @t mean(skipmissing(v)); @t quantile(skipmissing(v), 0.5)
println("# DataFrames"); d = DataFrame(hour = h, conc = v); @t d; @t dropmissing(d); @t dropmissing(d, :conc); @t describe(d); @t subset(d, :conc => ByRow(x -> !ismissing(x))); @t d[.!ismissing.(d.conc), :]; @t combine(d, :conc => (mean ∘ skipmissing) => :m); @t sort(d, :conc); @t combine(d, :conc => sum); @t d[d.conc .> 1, :]
println("# DataFrames, converted"); e = DataFrame(hour = h, conc = u); @t dropmissing(e); @t describe(e)
println("# CairoMakie"); @t fig(lines(h, v)); @t fig(scatter(h, v)); @t fig(hist(v)); @t fig(hist(collect(skipmissing(v)))); @t fig(lines(h, u))
println("# CSV"); @t (io = IOBuffer(); CSV.write(io, d); String(take!(io))); @t (io = IOBuffer(); CSV.write(io, e); String(take!(io)))
