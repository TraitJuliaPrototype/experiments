# Review of ftb, question (a): two tasks that each ask a check, no other compile.   julia -t 2 --project=<TraitWorld> race_two.jl <seconds>
using TraitWorld
const TW, CC = TraitWorld, Core.Compiler
struct A{T}; x::T; end
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@noinline s1(v::Int) = v + 1; @noinline s1(v::Float64) = 2; @noinline s1(v::UInt8) = 3
@noinline s1(v::Char) = 4; @noinline s1(v::Int32) = 5; @noinline s1(v::Nothing) = 6
good(i::Int) = s1(f(i).x)
# (`closed_check`, what `fully_typed` calls, made afresh: the library's own tables are not shared)
function errors()
    w = Base.get_world_counter()
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(good),Int}, 1, w)))
    return length(Base.invoke_in_typeinf_world(CC.closed_check, Any[mi], w)[1])
end
println("alone: ", errors(), " errors")
secs = parse(Float64, ARGS[1])
function many()
    t0 = time(); n = wrong = raised = 0
    while time() - t0 < secs
        n += 1
        try errors() == 0 || (wrong += 1) catch; raised += 1 end
    end
    return n, wrong, raised
end
ts = [Threads.@spawn(many()) for _ in 1:2]
println("two tasks, (checks, wrong, raised) each: ", fetch.(ts), "; in progress at the end: ", typeof(CC.CLOSED_ACTIVE[]))
