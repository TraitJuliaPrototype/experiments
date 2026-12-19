# w197-review: run in a process started from the system image sysbuild.jl's process wrote: what the process has of the
# library's state (`sysimg: …` lines), in a session or in a process that itself writes an output (SYSAFTER_EXIT=1: it
# ends after the lines, before writing anything).
hs(xs...) = (Core.println(Core.stderr, "sysimg: ", ccall(:jl_generating_output, Cint, ()) == 1 ? "output process: " : "session: ", xs...); nothing)
using TraitWorld
hs("library in the image: ", isdefined(Main, :Shape))
hs("__init__ ran: ", any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks))
hs("library callbacks ", count(f -> parentmodule(f) === TraitWorld, Base.package_callbacks), "; hints ",
   sum(l -> count(p -> (try parentmodule(p.second) === TraitWorld catch; false end), l), values(Base.Experimental._hint_handlers); init = 0))
try
    h = ccall(:jl_library_hooks, Any, ())::Core.SimpleVector
    hs("hooks: ", join([string(h[i], "=", h[i+1] isa Bool ? h[i+1] : h[i+1] === nothing ? "none" : "installed") for i in 1:2:length(h)], " "))
catch
    hs("hooks: unknown (no jl_library_hooks)")
end
hs("kept answers carried: ", length(TraitWorld._CHECKED), "; at Shape: ",
   join([string(k[1], "=", v === nothing ? "passed" : "failed") for (k, v) in TraitWorld._CHECKED if k isa Tuple && k[2] === Main.Shape], " "))
hs("cursor ", TraitWorld._ENTRY_CURSOR[], " of ", Int(ccall(:jl_activated_memberships_count, Csize_t, ())))
get(ENV, "SYSAFTER_EXIT", "0") == "1" && ccall(:_exit, Cvoid, (Cint,), 0)
hs("twice(Sq(3)): ", try string(Main.twice(Main.Sq(3))) catch e; "raised " * string(typeof(e)) end)
hs("twice(Sq(2.0)): ", try string(Main.twice(Main.Sq(2.0))) catch e; "raised " * string(typeof(e)) end)
# a method that breaks the check of Sq{Int64}, which the build's process checked (the fix) or no one checked (next)
r = try
    @eval Main area(q::Sq{Int64}) = 1
    "accepted"
catch e
    "refused: " * first(replace(sprint(showerror, e), '\n' => ' '), 200)
end
hs("area(::Sq{Int64}) returning an Int, defined after: ", r)
hs("twice(Sq(4)) after: ", try string(Main.twice(Main.Sq(4))) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 160) end)
