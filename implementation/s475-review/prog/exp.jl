# the cost of one question of the order on nested unions and intersections, and tuples (ms; the largest of 3)
using TraitWorld
for i in 1:40; Core.eval(Main, :(@trait $(Symbol(:S, i)))); Core.eval(Main, :(struct $(Symbol(:C, i)) end)); end
S(i) = getglobal(Main, Symbol(:S, i)); C(i) = getglobal(Main, Symbol(:C, i))
All(a...) = Base.invokelatest(Core.apply_type, Core.All, a...)
t(a, b) = minimum(@elapsed(Base.invokelatest(Base.morespecific, a, b)) for _ in 1:3) * 1e3
r(x) = round(x; digits = 3)
function run()
    for n in (4, 8, 16, 32)
        a = Tuple{Union{(S(i) for i in 1:n)...}}; b = Tuple{Union{(S(i) for i in 2:n+1)...}}
        c = Tuple{Union{(C(i) for i in 1:n)..., S(1)}}; d = Tuple{Union{(C(i) for i in 2:n+1)..., S(2)}}
        e = Tuple{All((S(i) for i in 1:n)...)}; f = Tuple{All((S(i) for i in 2:n+1)...)}
        println("n $n: union of sets ", r(t(a, b)), "  closed and a set ", r(t(c, d)), "  intersections ", r(t(e, f)), "  union, intersection ", r(t(a, f)), "  union with intersections ",
            r(t(Tuple{Union{(All(S(i), S(i+1)) for i in 1:n)...}}, Tuple{Union{(All(S(i), S(i+2)) for i in 1:n)...}}))); flush(stdout)
    end
    for d in 1:7     # intersections over unions over intersections
        nest(k, o) = k == 0 ? S(1 + o) : All(S(2k + o), Union{C(2k + o), nest(k - 1, o)})
        println("nested $d: ", r(t(Tuple{nest(d, 0)}, Tuple{nest(d, 1)})), "  in a union of 16: ", r(t(Tuple{nest(d, 0)}, Tuple{Union{nest(d, 1), (S(i) for i in 20:36)...}}))); flush(stdout)
    end
    for d in 1:9     # nested tuples with a union at the foot
        tn(k, x) = k == 0 ? x : Tuple{tn(k - 1, x), Int}
        println("tuple depth $d: with a set ", r(t(Tuple{tn(d, Union{C1,S1})}, Tuple{tn(d, Union{C2,S2})})), "  plain ", r(t(Tuple{tn(d, Union{Int,String})}, Tuple{tn(d, Union{Int,Float64})}))); flush(stdout)
    end
    for d in 1:9     # a union inside a tuple inside a union
        un(k, x) = k == 0 ? x : Union{Tuple{un(k - 1, x)}, Vector{Val{k}}}
        println("union/tuple depth $d: with a set ", r(t(Tuple{un(d, Union{C1,S1})}, Tuple{un(d, Union{C2,S2})})), "  plain ", r(t(Tuple{un(d, Union{Int,String})}, Tuple{un(d, Union{Int,Float64})}))); flush(stdout)
    end
end
run()
