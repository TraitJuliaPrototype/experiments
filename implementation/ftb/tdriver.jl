# w197-review: a trimmed build's driver that times its phases and can switch off one part of the library's work in the
# build's process (W197R_VARIANT), then runs the tree's juliac-buildscript.jl as it is, with the same arguments.
#   none      the build as it is
#   nomember  the member hook unset right after the library loads (no member is checked in the process)
#   nocb      the library's load callbacks taken out of Base.package_callbacks right after it loads
#   noimage   the image hook unset right after the library loads (images loaded later are not judged)
#   nodef     the definition hook unset right after the library loads (no definition is judged: the program's, the
#             build script's replacements of Base's methods)
# The packages of W197R_PKGS (TraitWorld first) are loaded before the build script, timed; the build script then
# includes the program, whose `using` finds them loaded. Lines `phase: …` on stderr.
const _W197R_T0 = time()
Base.cumulative_compile_timing(true)
Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
let t = time(), c = Base.cumulative_compile_time_ns()[1]
    @eval using TraitWorld
    Core.println(Core.stderr, "phase: TraitWorld loaded in ", round(time() - t, digits = 1), " s (compile ",
                 round((Base.cumulative_compile_time_ns()[1] - c) / 1e9, digits = 1), " s); its __init__ ran: ",
                 any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks))
end
let v = get(ENV, "W197R_VARIANT", "none")
    if v == "nomember"
        ccall(:jl_set_member_hook, Cvoid, (Any,), nothing)
    elseif v == "nocb"
        filter!(f -> parentmodule(f) !== TraitWorld, Base.package_callbacks)
    elseif v == "noimage"
        ccall(:jl_set_image_methods_hook, Cvoid, (Any,), nothing)
    elseif v == "noboth"
        ccall(:jl_set_member_hook, Cvoid, (Any,), nothing)
        ccall(:jl_set_method_definition_hook, Cvoid, (Any,), nothing)
    elseif v == "nodef"
        ccall(:jl_set_method_definition_hook, Cvoid, (Any,), nothing)
    end
    Core.println(Core.stderr, "phase: variant ", v, "; callbacks ", length(Base.package_callbacks))
end
let t = time(), c = Base.cumulative_compile_time_ns()[1]
    for p in split(get(ENV, "W197R_PKGS", ""))
        p == "TraitWorld" && continue
        @eval using $(Symbol(p))
    end
    Core.println(Core.stderr, "phase: other packages loaded in ", round(time() - t, digits = 1), " s (compile ",
                 round((Base.cumulative_compile_time_ns()[1] - c) / 1e9, digits = 1), " s)")
end
const _W197R_PROF = get(ENV, "W197R_PROFILE", "")   # a file: the build script's phase sampled, its flat profile written there
isempty(_W197R_PROF) || @eval using Profile
let t = time(), c = Base.cumulative_compile_time_ns()[1]
    bs = joinpath(Sys.BINDIR, "..", "..", "test", "trimming", "juliac-buildscript.jl")
    if isempty(_W197R_PROF)
        include(bs)
    else
        @eval begin
            Profile.init(n = 10^7, delay = 0.002)
            Profile.@profile include($bs)
            open($_W197R_PROF, "w") do io
                Profile.print(IOContext(io, :displaysize => (100000, 400)); format = :flat, sortedby = :count, mincount = 100, C = false)
                Profile.print(IOContext(io, :displaysize => (100000, 400)); format = :tree, maxdepth = 60, mincount = 200, C = false, noisefloor = 2)
            end
        end
    end
    Core.println(Core.stderr, "phase: build script (the program, the replacements) in ", round(time() - t, digits = 1),
                 " s (compile ", round((Base.cumulative_compile_time_ns()[1] - c) / 1e9, digits = 1), " s); to its end ",
                 round(time() - _W197R_T0, digits = 1), " s")
end
