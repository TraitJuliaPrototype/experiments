using TraitWorld
v(M) = (r = TraitWorld.Bounds.check_bounds(M); for x in r.verdicts; println("   ", x.verdict, " ", first(string(x.faults), 700)); end)
for (n, body) in (:P => "sum(x -> abs2(x - m), sort(v))", :R => "sum(x -> abs2(x - m), v)", :O => "sort(v)[1]")
    include_string(Main, "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport s\ns(v::Vector{T}, m::T) where {T <: FloatLike} = $body\nend")
    println(n); v(getglobal(Main, n))
end
module Q; struct T; end; end
if get(ENV, "WHICH", "plus") == "plus"
    Core.eval(Main, :(Base.:+(::Any, ::Q.T) = 1))
elseif ENV["WHICH"] == "div"
    Core.eval(Main, :(Base.:/(::Any, ::Q.T) = 1))
end
for n in (:P, :R, :O); println("after ", ENV["WHICH"], " ", n); v(getglobal(Main, n)); end
