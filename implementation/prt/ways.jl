# the ways a value is printed (criterion 1), included by the values' module: `cases.jl`, `ports.jl`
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
