# shared probes for the M1 gate scripts (plan §5 M1)

# all cached CodeInstances of a function, newest surface first
function all_cis(@nospecialize(f))
    out = Core.CodeInstance[]
    for m in methods(f)
        for mi in Base.specializations(m)
            isdefined(mi, :cache) || continue                       # no CodeInstance yet
            ci = getfield(mi, :cache)::Core.CodeInstance
            while ci !== nothing
                push!(out, ci)
                ci = isdefined(ci, :next) ? ci.next : nothing  # the last link's next is undefined
            end
        end
    end
    return out
end

# the world the current task is executing in
curworld() = Base.tls_world_age()

# The negatives a CodeInstance relied on (W-141; compiler §4.8): the signatures of `Core.implements` it
# holds as edges at the method table, with no method. `absence_member(sig)` is the pair's type,
# `absence_set(sig)` its set.
function absences(ci)
    es = ci.edges; out = Any[]
    for i in 1:length(es)-1
        s = es[i]
        (es[i+1] === Core.methodtable && s isa Type) || continue
        u = Base.unwrap_unionall(s)
        u isa DataType && u <: Tuple && length(u.parameters) == 3 && u.parameters[1] === typeof(Core.implements) && push!(out, s)
    end
    return out
end
_typearg(p) = (q = p.parameters[1]; q isa TypeVar ? q.ub : q)
absence_member(sig) = _typearg(Base.unwrap_unionall(sig).parameters[3])
absence_set(sig) = _typearg(Base.unwrap_unionall(sig).parameters[2])
# whether the method table keeps `ci` as a dependent of the signature `sig`
function absence_kept(sig, ci)
    be = Core.methodtable.backedges
    for k in 2:2:length(be)
        isassigned(be, k) || continue
        v = be[k]
        v isa Vector || continue
        for i in 1:2:length(v)-1
            v[i+1] === ci && v[i] == sig && return true
        end
    end
    return false
end

# The gates of interrupts (n203 to n205): a SIGINT raised at a chosen place, without timing. Such a gate calls
# `Base.exit_on_sigint(false)` first
# raised and arrived: pending, not thrown yet (this function has no safepoint)
@noinline function sigint!()
    ccall(:kill, Cint, (Cint, Cint), ccall(:getpid, Cint, ()), 2)
    while unsafe_load(cglobal(:jl_signal_pending, Cint)) == 0
        ccall(:usleep, Cint, (Cuint,), 20)
    end
    return nothing
end
# the same, and left for the next release of a runtime lock to throw, as one that arrives just before it: a region that
# holds signals defers it, and the normal end of a `try` ends the region without throwing it
@noinline function sigint_at_next_release!()
    try
        ccall(:jl_sigatomic_begin, Cvoid, ())
        sigint!()
        GC.safepoint()
    catch
    end
    return nothing
end
# `f()` on another thread, its value or its exception; past the limit the process ends here, with nothing compiled (the
# other thread may hold the compiler's lock)
function elsewhere(f, what::String, limit = 10)
    t = Threads.@spawn try; Base.invokelatest(f); catch e; e; end
    t0 = time()
    while !istaskdone(t) && time() - t0 < limit
        ccall(:usleep, Cint, (Cuint,), 1000); GC.safepoint()
    end
    if !istaskdone(t)
        ccall(:jl_safe_printf, Cvoid, (Cstring, Cstring...), "ERROR: %s: no end\n", what)
        ccall(:_exit, Cvoid, (Cint,), 1)
    end
    return fetch(t)
end
interrupted(f) = (try; Base.invokelatest(f); catch e; e; end) isa InterruptException
# ends the process at once: a thread may be waiting for ever
fails(msg...) = (println(stderr, "ERROR: ", msg...); ccall(:_exit, Cvoid, (Cint,), 1))

# A julia at a real prompt, on a terminal of its own (n276): `enter(p, text)` pastes an input, presses Enter, and gives what
# is printed up to the next prompt, without the terminal's control sequences
mutable struct AtPrompt
    process::Base.Process
    terminal::Base.TTY
    printed::Vector{UInt8}
end
function at_prompt(cmd::Cmd; prompt::Bool = true)
    flags = Base.Filesystem.JL_O_RDWR | Base.Filesystem.JL_O_NOCTTY
    m = ccall(:posix_openpt, Cint, (Cint,), flags)
    (m >= 0 && ccall(:grantpt, Cint, (Cint,), m) == 0 && ccall(:unlockpt, Cint, (Cint,), m) == 0) || error("no terminal to be had")
    s = RawFD(ccall(:open, Cint, (Ptr{UInt8}, Cint, UInt32...), ccall(:ptsname, Ptr{UInt8}, (Cint,), m), flags))
    p = run(pipeline(addenv(cmd, "TERM" => "xterm", "COLUMNS" => "200", "LINES" => "50"); stdin = s, stdout = s, stderr = s); wait = false)
    ccall(:close, Cint, (Cint,), s)
    a = AtPrompt(p, Base.TTY(RawFD(m)), UInt8[])
    @async try
        while isopen(a.terminal)
            append!(a.printed, readavailable(a.terminal))
        end
    catch                                                  # (the process has ended)
    end
    prompt && next_prompt(a, 0)
    return a
end
_plain(b::Vector{UInt8}) = replace(String(copy(b)), r"\e\[[0-9;?]*[a-zA-Z]|\e[=>]|\a|\r" => "")
function next_prompt(a::AtPrompt, from::Int, limit = 120)
    t0 = time()
    while true
        n = length(a.printed); sleep(0.1)                  # (nothing more comes after it: a prompt can be drawn twice)
        n == length(a.printed) && endswith(_plain(a.printed[from+1:end]), "julia> ") && return _plain(a.printed[from+1:end])
        (time() - t0 < limit && process_running(a.process)) || error("no prompt after ", limit, " s: ", _plain(a.printed[from+1:end]))
    end
end
function enter(a::AtPrompt, text::String)
    write(a.terminal, "\e[200~", text, "\e[201~")
    n = -1
    while n != length(a.printed)                           # the echo has ended
        n = length(a.printed); sleep(0.2)
    end
    write(a.terminal, "\r")
    return next_prompt(a, n)
end
leave(a::AtPrompt) = (write(a.terminal, "\x04"); wait(a.process))
