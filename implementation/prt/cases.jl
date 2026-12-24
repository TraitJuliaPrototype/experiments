# The values and the ways they are printed (criterion 1): loaded by the check (`check.jl`), by the build's process, and by
# the session whose text the binary's is compared with.
module Cases
struct Pt; x::Float64; y::Int; end
struct Holds; a::Any; b::Vector{Int}; end
@enum Fruit apple pear
const VALUES = Dict{String,Function}()
const NAMES = String[]
macro value(name, ex)
    f = Symbol("v_", name)
    esc(quote; $f() = $ex; VALUES[$(string(name))] = $f; push!(NAMES, $(string(name))); end)
end
# surf's 22 types
@value floats [1.0, 2.5, -0.125]
@value ints [1, 2, 3]
@value strings ["a", "b\"c", "ü"]
@value gaps Union{Missing,Float64}[1.0, missing, 3.25]
@value matrix [1.0 2.5; -3.0 4.125]
@value nt (; a = 1, b = 2.5)
@value tuple (1, "x")
@value pair "k" => 1
@value dict Dict("a" => 1, "b" => 2)
@value set Set([1, 2, 3])
@value range 1:10
@value symbol :abc
@value float32 1.5f0
@value complex 1.0 + 2.0im
@value maybe_missing (Base.inferencebarrier(1.5)::Union{Missing,Float64})
@value maybe_nothing (Base.inferencebarrier(nothing)::Union{Nothing,Int})
@value nested [[1, 2], Int[], [3]]
@value rational 3 // 4
@value some Some(1)
@value anys Any[1, "a", nothing, 2.5, :s, missing, 1.5f0, 'c', true]
@value pt Pt(1.5, 2)
@value pts [Pt(1.5, 2), Pt(-0.5, 3)]
# more
@value f32s Float32[1.5, 2.25, 1f10]
@value f16s Float16[1.5]
@value bools [true, false]
@value chars ['a', 'ü']
@value symbols [:a, :b]
@value uints UInt8[1, 2, 255]
@value complexes [1.0 + 2.0im, -0.5 - 1.0im]
@value rationals [1 // 2, 3 // 4]
@value missings [missing, missing]
@value nothings Union{Nothing,Int}[1, nothing]
@value long collect(1:100)
@value longf [k / 7 for k in 1:60]
@value wide [i * j / 3 for i in 1:3, j in 1:40]
@value big [i * j / 3 for i in 1:60, j in 1:40]
@value imatrix [1 2 3; 4 5 6]
@value smatrix ["a" "bcd"; "ef" "g"]
@value gmatrix Union{Missing,Float64}[1.0 missing; 2.5 3.0]
@value cube reshape(collect(1.0:12.0), 2, 3, 2)
@value col reshape([1.0, 2.0], 2, 1)
@value empty_v Float64[]
@value empty_s String[]
@value empty_m zeros(0, 3)
@value empty_d Dict{String,Int}()
@value empty_set Set{Int}()
@value empty_t ()
@value empty_nt (;)
@value empty_any []
@value zerodim fill(1.5)
@value one_t (1,)
@value one_nt (; a = [1.0, 2.0])
@value deep [(; g = "low", c = [1.0, 2.0]), (; g = "high", c = [3.0])]
@value nts [(; c0 = 11.25, k = 0.2), (; c0 = 9.5, k = 0.125)]
@value tuples [(1, 2.0), (3, 4.0)]
@value pairs_ ["a" => 1.0, "b" => 2.0]
@value pairpair "a" => ("b" => [1, 2])
@value dictv Dict("a" => [1.0, 2.0])
@value dictd Dict(1 => Dict("x" => 1.5))
@value dictnt Dict(:a => (; x = 1, y = 2.5f0))
@value dictany Dict{String,Any}("n" => 1)
@value setv Set([[1, 2]])
@value sets Set(["x"])
@value keys_ keys(Dict("a" => 1))
@value vals_ values(Dict("a" => 1.5))
@value view_ view([1.0, 2.0, 3.0], 2:3)
@value steps 1:2:9
@value frange 0.0:0.5:2.0
@value lin range(0.0, 1.0; length = 5)
@value subs split("a b c")
@value bits BitVector([true, false])
@value tnest ((1, 2.0), "a", [1.5f0], nothing)
@value ntnest (; a = (; b = 1.0, c = "x"), d = [1, 2], e = missing)
@value holds Holds(1, [1, 2])
@value holds2 Holds([1.5, 2.5], [1, 2])
@value anyv Any[[1, 2], ["a"], Any[1, 2.0]]
@value anym Any[1 "a"; 2.5 nothing]
@value nany (; a = Any[1, "b"])
@value reals Real[1, 2.5]
@value enum_ apple
@value enums [apple, pear]
@value type_ Vector{Int}
@value types_ [Int, Float64]
@value ref Ref(1.5)
@value str "a\nb"
@value vecs [Pt[], [Pt(1.0, 1)]]
@value adj [1.0, 2.0]'
@value digits_ [0.1 + 0.2, 1 / 3, 1e100, NaN, Inf, -0.0, 1e-5]

const WAYS = Dict{String,Function}()
const WNAMES = String[]
macro way(name, ex)
    f = Symbol("w_", name)
    esc(quote; $f(x) = ($ex; nothing); WAYS[$(string(name))] = $f; push!(WNAMES, $(string(name))); end)
end
@way println println(x)
@way print print(x)
@way string print(string("s ", x))
@way interp print("i $x j $(x)")
@way repr print(repr(x))
@way show show(x)
@way plain show(stdout, MIME"text/plain"(), x)
@way repr_plain print(repr(MIME"text/plain"(), x))
@way compact show(IOContext(stdout, :compact => true), x)
@way limit show(IOContext(stdout, :limit => true), x)
@way prompt show(IOContext(stdout, :limit => true, :displaysize => (14, 60)), MIME"text/plain"(), x)
@way narrow show(IOContext(stdout, :limit => true, :compact => true, :displaysize => (8, 30)), MIME"text/plain"(), x)
@way sprintc print(sprint(show, x; context = :compact => true))
@way join print(join(x, ", "))
@way joinl print(join(x, ", ", " and "))
can_join(@nospecialize(T)) = T <: Union{AbstractArray,Tuple,AbstractSet,AbstractDict,AbstractString} || T <: NamedTuple
applies(w, @nospecialize(T)) = !startswith(w, "join") || can_join(T)
end
