# Which task infers what: each time inference takes an instance under way (`engine_reserve`), the task, the thread and what the task
# has in progress are counted, and compared with whose code is asked for. Included first, in a session or in a build's script; it
# compiles the compiler's callers of `engine_reserve` again in the process (about a minute). `who_report()` prints the table.
const WHO_N = zeros(Int, 9 * 64)                      # [in progress: none, check, build][asked for: a session's, a check's, an output's][thread]
const WHO_TASKS = Any[Any[] for _ in 1:3*64]          # [in progress][thread]: the tasks
const WHO_OTHER = zeros(Int, 64)                      # a check's code asked for by a task that has another check, or none, in progress
function who_report(io = Core.stderr)
    P = ("nothing", "a check", "the build"); W = ("a session's", "a check's", "the output's"); every = Any[]
    n(k, w) = sum(WHO_N[k + 3 * (w - 1) + 9 * (i - 1)] for i in 1:64)
    for k in 1:3
        ts = Any[]; threads = 0
        for i in 1:64
            threads += !isempty(WHO_TASKS[k + 3 * (i - 1)])
            for t in WHO_TASKS[k + 3 * (i - 1)]; any(x -> x === t, ts) || push!(ts, t); any(x -> x === t, every) || push!(every, t); end
        end
        Core.println(io, "who: in progress ", P[k], ": tasks ", length(ts), ", threads ", threads, "; asked for: ", W[1], " ", n(k, 1), ", ", W[2], " ", n(k, 2), ", ", W[3], " ", n(k, 3))
    end
    Core.println(io, "who: ", length(every), " tasks in all; a check's code asked for by a task without that check in progress: ", sum(WHO_OTHER))
end
who_report(); const WHO_WORLD = Base.get_world_counter()
Core.eval(Core.Compiler, quote
    function engine_reserve(mi::MethodInstance, @nospecialize(owner), policy::Cint)
        a = closed_active(); t = ccall(:jl_get_current_task, Ref{Task}, ()); i = Int(ccall(:jl_threadid, Int16, ())) + 1
        k = a === nothing ? 1 : a isa ClosedCheck ? 2 : 3
        w = owner isa ClosedCheck ? 2 : (owner === nothing && policy >= POLICY_FOR_OUTPUT - 1) ? 3 : 1
        N = $WHO_N; O = $WHO_OTHER; j = k + 3 * (w - 1) + 9 * (i - 1)
        N[j] += 1
        w == 2 && a !== owner && (O[i] += 1)
        ts = $WHO_TASKS[k + 3 * (i - 1)]::Vector{Any}; seen = false
        for x in ts; x === t && (seen = true); end
        seen || push!(ts, t)
        return ccall(:jl_engine_reserve_policy, Any, (Any, Any, Cint), mi, owner, policy)::CodeInstance
    end
    # (a build's exit hooks run before its output is compiled: the table at the compile's start and end)
    function compile_and_emit_native(worlds::Vector{UInt}, trim_mode::UInt8, external_linkage::Bool, newmodules, mod_array, all::Bool,
                                     module_init_order::Vector{Any}, ext_foreign_cis::Vector{Any})
        Core.println(Core.stderr, "who: before the output"); Core._call_in_world($WHO_WORLD, $who_report)
        b = closed_build_state(); b.output = true; active = closed_active!(b)
        try
            return native_output(worlds, trim_mode, external_linkage, newmodules, mod_array, all, module_init_order, ext_foreign_cis)
        finally
            closed_active!(active)
            Core.println(Core.stderr, "who: after the output"); Core._call_in_world($WHO_WORLD, $who_report)
            for ts in $WHO_TASKS; empty!(ts::Vector{Any}); end     # (an image holds no task)
        end
    end
end)
Base.invokelatest(Core.Compiler.activate_codegen!)
