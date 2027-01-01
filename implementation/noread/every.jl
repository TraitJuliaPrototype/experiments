# every.jl [<shard> <of>]: each exported function of Base (and of `Iterators`), called once at each shape of arguments below that Julia's method takes and answers,
# in a fully typed body at an open item type that returns it, at the result's type (read off a run at `Item`, `Key` or `Float32`): one line each,
# `<function> <shape> <bound> <result> pass|<the first refusal> <what Julia says at items and keys with no operation of their own>`. every.py compares two arms,
# and lists the calls that pass at any type and raise a MethodError at such an item: a row, or a rule of the check, that leaves out what the function asks of it.
#     [A=base] tools-local/onnode.sh -c 24 -m 120G -t 1:00:00 -- bash every.sh
using TraitWorld
const SH, OF = length(ARGS) >= 2 ? (parse(Int, ARGS[1]), parse(Int, ARGS[2])) : (0, 1)
# what is no operation on values, or waits, ends the process, writes or reads the world
const NOT = Set(split("""exit atexit run sleep wait read write rm mkdir mkpath mktemp mktempdir cp mv open close download redirect_stdout redirect_stderr redirect_stdin redirect_stdio readline readlines eachline
 readuntil readavailable readchomp readlink countlines cd chmod chown touch symlink hardlink pipeline detach kill process_exited success include evalfile eval invoke invokelatest invoke_in_world ccall cglobal
 pointer pointer_from_objref unsafe_load unsafe_store! unsafe_copyto! unsafe_wrap unsafe_string unsafe_pointer_to_objref unsafe_read unsafe_write unsafe_trunc unsafe_modify! unsafe_replace! unsafe_swap! unsafe_convert
 finalize finalizer gc_bytes gc_live_bytes code_lowered code_typed code_ircode precompile __precompile__ methods which functionloc methodswith display displayable pushdisplay popdisplay redisplay
 schedule yield yieldto task_local_storage notify lock unlock trylock islocked put! take! fetch bind current_task asyncmap asyncmap! errormonitor ENV peek seek seekstart seekend skip mark unmark reset ismarked flush truncate
 isinteractive rethrow throw error backtrace catch_backtrace stacktrace systemerror windowserror time time_ns rand randn walkdir readdir stat lstat ispath isfile isdir islink mtime ctime filemode filesize pwd homedir
 rename sizehint! macroexpand gensym Base Core Main nameof parentmodule pkgdir pkgversion moduleroot show print println printstyled dump summary showerror print_matrix redirect getpid gethostname bytesavailable
 eof isopen isreadable iswritable isreadonly process_running fdio fd connect listen accept ntoh hton ltoh htol reinterpret which cconvert @ccallable hasmethod applicable method_exists copymutable esc disable_sigint reenable_sigint
 fieldname fieldnames fieldcount fieldoffset fieldtype fieldtypes typeintersect typejoin promote_rule setfield! swapfield! modifyfield! replacefield! setfieldonce! setproperty! swapproperty! modifyproperty! replaceproperty! setpropertyonce!"""))
# the shapes: the signature's arguments, the call's, and values of each
const SHAPES = [
    ("v::Vector{T}", "v", v -> (v,)), ("m::Matrix{T}", "m", 0), ("s::Set{T}", "s", 0), ("d::Dict{K,T}", "d", 0), ("p::Pair{K,T}", "p", 0), ("x::T", "x", 0), ("t::Tuple{T,T}", "t", 0), ("v::Vector{T}", "T", 0),
    ("v::Vector{T}, w::Vector{T}", "v, w", 0), ("v::Vector{T}, x::T", "v, x", 0), ("v::Vector{T}, x::T", "x, v", 0), ("v::Vector{T}, i::Int", "v, i", 0), ("v::Vector{T}, r::UnitRange{Int}", "v, r", 0), ("v::Vector{T}, b::Vector{Bool}", "v, b", 0), ("v::Vector{T}", "v, :", 0), ("v::Vector{T}", "T, v", 0), ("v::Vector{T}, i::Int", "T, i", 0),
    ("x::T, y::T", "x, y", 0), ("x::T, i::Int", "x, i", 0), ("m::Matrix{T}, i::Int", "m, i", 0), ("m::Matrix{T}, q::Matrix{T}", "m, q", 0), ("m::Matrix{T}, v::Vector{T}", "m, v", 0), ("m::Matrix{T}, x::T", "m, x", 0), ("m::Matrix{T}", "m, :", 0),
    ("d::Dict{K,T}, e::Dict{K,T}", "d, e", 0), ("d::Dict{K,T}, k::K", "d, k", 0), ("d::Dict{K,T}, p::Pair{K,T}", "d, p", 0), ("d::Dict{K,T}, k::K", "k, d", 0), ("k::K, x::T", "k, x", 0),
    ("s::Set{T}, u::Set{T}", "s, u", 0), ("s::Set{T}, x::T", "s, x", 0), ("s::Set{T}, x::T", "x, s", 0), ("s::Set{T}, v::Vector{T}", "s, v", 0), ("s::Set{T}, v::Vector{T}", "v, s", 0),
    ("v::Vector{T}", "y -> isequal(y, y), v", 0), ("v::Vector{T}", "string, v", 0), ("v::Vector{T}", "y -> (y, 1), v", 0), ("m::Matrix{T}", "y -> isequal(y, y), m", 0), ("m::Matrix{T}", "string, m", 0), ("s::Set{T}", "y -> isequal(y, y), s", 0), ("s::Set{T}", "string, s", 0), ("d::Dict{K,T}", "y -> isequal(y, y), d", 0), ("d::Dict{K,T}", "last, d", 0), ("v::Vector{T}", "isless, v", 0), ("v::Vector{T}, w::Vector{T}", "isequal, v, w", 0),
    ("v::Vector{T}, i::Int, x::T", "v, i, x", 0), ("v::Vector{T}, i::Int, x::T", "v, x, i", 0), ("v::Vector{T}, i::Int, j::Int", "v, i, j", 0), ("v::Vector{T}, w::Vector{T}, u::Vector{T}", "v, w, u", 0), ("v::Vector{T}, w::Vector{T}, r::UnitRange{Int}", "v, w, r", 0), ("v::Vector{T}, i::Int, j::Int", "T, i, j", 0), ("x::T, i::Int, j::Int", "x, i, j", 0), ("x::T, y::T, z::T", "x, y, z", 0),
    ("m::Matrix{T}, i::Int, j::Int", "m, i, j", 0), ("m::Matrix{T}, j::Int", "m, :, j", 0), ("m::Matrix{T}, i::Int", "m, i, :", 0), ("m::Matrix{T}, r::UnitRange{Int}, j::Int", "m, r, j", 0), ("m::Matrix{T}, r::UnitRange{Int}", "m, r, :", 0), ("m::Matrix{T}, r::UnitRange{Int}", "m, r, r", 0), ("m::Matrix{T}", "m, :, :", 0),
    ("m::Matrix{T}, x::T, i::Int, j::Int", "m, x, i, j", 0), ("m::Matrix{T}, v::Vector{T}, j::Int", "m, v, :, j", 0), ("m::Matrix{T}, v::Vector{T}, i::Int", "m, v, i, :", 0), ("v::Vector{T}, x::T, i::Int", "v, i, x, x", 0),
    ("d::Dict{K,T}, k::K, x::T", "d, k, x", 0), ("d::Dict{K,T}, k::K, x::T", "d, x, k", 0), ("d::Dict{K,T}, e::Dict{K,T}, h::Dict{K,T}", "d, e, h", 0), ("s::Set{T}, u::Set{T}, h::Set{T}", "s, u, h", 0), ("d::Dict{K,T}, e::Dict{K,T}", "(a, b) -> a, d, e", 0), ("d::Dict{K,T}, k::K", "d, k, nothing", 0)]
struct Item; n::Int; end
struct Key; n::Int; end
struct Bare; n::Int; end
struct BareKey; n::Int; end
Base.isless(a::Item, b::Item) = isless(a.n, b.n)
Base.isless(a::Key, b::Key) = isless(a.n, b.n)
function values(X)
    A_KEY, B_KEY = (eltype(X) === Bare ? BareKey : Key).(1:2)
    return Dict{Symbol,Any}(:T => eltype(X), :v => copy(X), :w => copy(X), :u => copy(X), :m => [X[1] X[2]; X[3] X[1]], :q => [X[1] X[2]; X[3] X[1]], :s => Set(X), :h => Set(X), :d => Dict(A_KEY => X[1], B_KEY => X[2]), :e => Dict(B_KEY => X[1]), :p => A_KEY => X[1], :k => A_KEY,
    :t => (X[1], X[2]), :x => X[1], :y => X[2], :z => X[3], :i => 1, :j => 2, :r => 1:2, :b => [true, false, true])
end
# the type of Julia's answer at a concrete item type, as a signature writes it; `nothing`: none, or a type of no name there
function answers(f, call, X; raised = false)
    d = values(X)
    occursin("d, e, h", call) && (d[:h] = Dict((eltype(X) === Bare ? BareKey : Key)(3) => X[2])); occursin("s, u", call) && (d[:u] = Set(X[1:1]))
    M = Module()
    for (k, x) in d; Core.eval(M, :($k = $x)); end
    R = try typeof(Core.eval(M, Expr(:call, f, Meta.parse("($call,)").args...))) catch e; return raised && e isa MethodError ? string("raises: no ", e.f) : nothing end
    raised && return "answers"
    r = replace(string(R), r"\b(Main\.)?Item\b" => "T", r"\b(Main\.)?Key\b" => "K", (X[1] isa Float32 ? (r"\bFloat32\b" => "T",) : ())...)
    return occursin(r"#|Anonymous|typeof\(Main", r) ? nothing : r
end
const FS = Tuple{String,Any}[]
for (M, pre) in ((Base, "Base."), (Base.Iterators, "Iterators."))
    for n in names(M)
        (Base.isexported(M, n) && isdefined(M, n) && !(string(n) in NOT) && !startswith(string(n), "@")) || continue
        f = getglobal(M, n)
        (f isa Function && !(f isa Core.Builtin) || any(g -> g === f, (Dict, Set, Vector, Array, Matrix, Pair, Ref, Some, String, Tuple, CartesianIndices, LinearIndices, BitSet, BitVector))) || continue
        any(x -> x[2] === f, FS) || push!(FS, (string(pre, ":(", n, ")"), f))
    end
end
const ORDERS = redirect_stdout(() -> [(name, f, sig, call) for (name, f) in FS for (sig, call, _) in SHAPES], devnull)
const todo = NTuple{6,String}[]
for (i, (name, f, sig, call)) in enumerate(ORDERS)
    i % OF == SH || continue
    at(X) = redirect_stdio(() -> answers(f, call, X); stdout = devnull, stderr = devnull)
    R = at([Item(1), Item(2), Item(3)])
    if R === nothing
        R = at([1.5f0, 2.5f0, 3.5f0])
        R === nothing || push!(todo, (name, sig, call, "<:FloatLike", R, "-"))
    else
        B = redirect_stdio(() -> answers(f, call, [Bare(1), Bare(2), Bare(3)]; raised = true); stdout = devnull, stderr = devnull)
        push!(todo, (name, sig, call, "", R, something(B, "raises another error")), (name, sig, call, "<:Comparable", R, "-"))
    end
end
row(x...) = println(join(x, '\t'))
# a module of them, or, where it is refused, what it says of each
function ask(ts, n)
    body = join(["function g$i($sig)::$R where {" * (occursin("K", sig) ? "K,T$w" : "T$w") * "}\n    return $name($call)\nend" for (i, (name, sig, call, w, R, B)) in enumerate(ts)], "\n")
    said = try
        redirect_stderr(() -> include_string(Main, "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport $(join(["g$i" for i in eachindex(ts)], ", "))\n$body\nend", "$n.jl"), devnull); ""
    catch e
        while e isa LoadError; e = e.error; end
        sprint(showerror, e)
    end
    if said != "" && !occursin("PackageCheckError", said) && length(ts) > 1
        h = length(ts) ÷ 2
        return (ask(ts[1:h], n * "a"); ask(ts[h+1:end], n * "b"))
    end
    for (i, (name, sig, call, w, R, B)) in enumerate(ts)
        m = match(Regex("^  g$i: (.*)\$", "m"), said)
        row(name, call, "T" * w, R, m === nothing ? (occursin("PackageCheckError", said) || said == "" ? "pass" : first(replace(said, '\n' => ' ', '\t' => ' '), 200)) : first(m[1], 300), B)
    end
end
for (j, ts) in enumerate(Iterators.partition(todo, 40)); ask(collect(ts), "Q$(SH)x$j"); end
