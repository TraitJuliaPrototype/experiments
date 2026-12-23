# can the elements Statistics' tests use be members? A trait of the author's own, and each element type tried
module Statistics
using TraitWorld; @warn_not_fully_typed @trait_module
export Avg, avg, avgtype, avgdiv, avgadd, ap
avgtype(::Type{T}) where {T} = Base.promote_op(/, T, Int)
@trait Avg{R} begin
    R = avgtype(Self)
    avgadd(a::Avg, b::Self)::Self
    avgdiv(a::Avg{R}, n::Int)::R
end
function avg(v::Indexable{T})::R where {R, T <: Avg{R}}
    k = firstindex(v)
    s = v[k]
    for i in k+1:k+length(v)-1
        s = avgadd(s, v[i])
    end
    return avgdiv(s, length(v))
end
(ap(f::Callable{Tuple{T}, R}, x::T)::R) where {T, R} = f(x)
end
for T in (Float64, Int, Complex{Int}, Missing, Number, Union{Missing, Float64}, Any)
    r = try
        if !(T isa Union)
            Core.eval(Statistics, :(avgadd(a::$T, b::$T) = (a + b)::$T; avgdiv(a::$T, n::Int) = a / n; @implement Avg $T)); end
        "joined"
    catch e; "does not join: " * first(replace(sprint(showerror, e), r"\s+" => " "), 260) end
    println("P\t", T, "\t", r)
end
for v in ([1.0, 2.0], [1, 2], [1 + im, 2], Union{Missing, Float64}[1.0, missing], Number[1, 1.5, 2 + 3im], Any[1, 2.0], collect(x for x in (1, 2.0)))
    println("Q\t", typeof(v), "\t", try string(Base.invokelatest(Statistics.avg, v)) catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
end
println("Q\tap(sqrt, 4.0)\t", try string(Statistics.ap(sqrt, 4.0)) catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 300) end)
# the abstract element types with the parameter stated, as the message asks
for (T, W) in ((Number, "Avg{Number} Number"), (Any, "Avg{Any} Any"))
    println("P2\t", T, "\t", try Core.eval(Statistics, Meta.parse("(@implement $W; \"joined\")")) catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 300) end)
end
for v in (Number[1, 1.5, 2 + 3im], Any[1, 2.0])
    println("Q2\t", typeof(v), "\t", try string(Base.invokelatest(Statistics.avg, v)) catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
end
