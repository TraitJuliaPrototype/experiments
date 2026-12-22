# E-782: plain trimmed programs whose methods have only instances with no hash. What is Julia's shared empty memory in the
# binary? TRIM_V picks the program.
const V = parse(Int, get(ENV, "TRIM_V", "1"))
const Tag = Tuple{Union{Int,Nothing},Int}
@noinline n1(@nospecialize(o::Tuple{Union{Int,Nothing},Int}), y) = o[2]
@noinline h1(o, y) = 1
@noinline n2(@nospecialize(o::Tuple{Union{Int,Nothing},Int}), y, z) = o[2] + 1
@static if V == 1            # nothing else held
    const MS = Method[only(methods(n1))]
elseif V == 2                # two such methods
    const MS = Method[only(methods(n1)), only(methods(n2))]
elseif V == 3                # the methods are held by no constant of the program: reached by its instances alone
    const MS = Method[]
elseif V == 4                # the control: the methods' instances have a hash
    const MS = Method[only(methods(h1))]
end
@noinline function show_empty()
    e = unsafe_load(cglobal(:jl_an_empty_memory_any, Any))
    if e isa Memory{Any}
        (Core.print("the shared empty memory: Memory{Any} of "); Core.println(length(e)))
    elseif e isa Memory{UInt8}
        (Core.print("the shared empty memory: WRONG, a Memory{UInt8} of "); Core.println(length(e)))
        for i in 1:length(e); e[i] == 0 || Core.println(e[i]); end
    else
        Core.println("the shared empty memory: WRONG, another object")
    end
end
function (@main)(args)
    r = Ref{Tag}((nothing, 1))
    x = V == 4 ? h1(1, 1) + h1(1.0, 1) : n1(r[], 1) + n1(r[], 1.0)
    V == 2 && (x += n2(r[], 1, 1) + n2(r[], 1.0, 1))
    Core.println(x)
    show_empty()
    for m in MS
        s = getfield(m, :specializations); k = getfield(m, :speckeyset); 
        Core.print("a list of "); Core.print(s isa Core.SimpleVector ? length(s) : -1)
        Core.println(k === unsafe_load(cglobal(:jl_an_empty_memory_any, Any)) ? ", its index is the shared memory" : ", its index is its own")
    end
    return 0
end
