# "Unreachable reached" met by model.jl: which expression (each kind in a process of its own)
k = ARGS[1]
if k == "typetv"          # Type{t} of a TypeVar in a branch, bounded by a computed type
    @noinline f(b, w) = (t = TypeVar(:S, b); UnionAll(t, w === :V ? Vector{t} : Type{t}))
    println(f(Int, :V)); println(f(Int, :T))
elseif k == "rec"
    j(e::Symbol, tv) = e === :Any ? Any : Int
    function j(e, tv)
        k = e[1]; k === :var && return tv[e[2]]
        k === :U && return Union{j(e[2], tv), j(e[3], tv)}
        k === :V && return Vector{j(e[2], tv)}
        k === :T && return Type{j(e[2], tv)}
        Tuple{j(e[2], tv), j(e[3], tv)}
    end
    T = TypeVar(:T, Union{}, Any)
    for e in ((:U, :Int, :Any), (:V, :Int), (:T, :Int), (:P, :Int, :Any), (:var, 1), (:V, (:var, 1)), (:T, (:var, 1)), (:U, :Int, (:var, 1)), (:P, :Int, (:var, 1)))
        println(e); flush(stdout); println("   ", j(e, TypeVar[T]))
    end
elseif k == "all"
    j(e::Symbol, tv) = e === :Any ? Any : Int
    function j(e, tv)
        k = e[1]
        k === :A && return Core.All{j(e[2], tv), j(e[3], tv)}
        Tuple{j(e[2], tv), j(e[3], tv)}
    end
    println(j((:P, :Int, :Any), 1)); println(j((:A, :Int, :Any), 1))
elseif k == "ua"
    j(e::Symbol, tv) = e === :Any ? Any : Int
    function j(e, tv)
        k = e[1]
        if k === :VU || k === :TU
            t = TypeVar(:S, j(e[2], tv)); return UnionAll(t, k === :VU ? Vector{t} : Type{t})
        end
        Tuple{j(e[2], tv), j(e[3], tv)}
    end
    println(j((:P, :Int, :Any), 1)); println(j((:VU, :Int), 1)); println(j((:TU, :Int), 1))
end
