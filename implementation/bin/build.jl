# build.jl <program> <bundle|plain> <out>: one of the programs, built by `make_executable` from a session that ran its code.
# program: `target` (../sch/sessions/target.jl, its inputs before the build given as the session's) or an app of ../w135/apps.
# The session's own output goes to <SES>/ where that is set: what the program's output is compared with.
using TraitWorld
const APP, FORM, OUT = ARGS
if APP == "target"
    blocks = String[]
    for l in eachline(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"))
        startswith(l, "#-- 7 the binary") && break
        startswith(l, "#--") ? push!(blocks, "") : (blocks[end] *= l * "\n")
    end
    for (i, b) in enumerate(blocks)
        redirect_stdout(devnull) do
            Base.include_string(Main, b, "REPL[$i]")
        end
    end
    global options = (; session = blocks)
else
    include(joinpath(@__DIR__, "..", "w135", "apps", APP * ".jl"))
    global options = (;)
end
FORM == "bundle" && (options = (; options..., bundle = true))
t = @elapsed make_executable(main, OUT; options...)
println("built $APP $FORM in $(round(t; digits = 1)) s")
exit(0)      # (an app of w135 marks its `main` with `@main`: the script would run it)
