# Gate (compiler §10.4; finding 366): no top-level block returns a failed member's value, whichever task's drain or check
# failed the use. Two tasks make the FIRST use of a member at the moment the main task evaluates a block that folds a use of
# it through a function with no `try`: the block keeps no edge to the use, so only the count of failed notes tells. In a child
# process with three threads, for 10 s (about 1,500 blocks): none returns a value. On `next` three blocks in four return `1.5`,
# on julia w352 one in two (E-746). A block that ends by finding 369 (an internal error in inference, on every build) raises a
# `TypeError`: printed, not counted.
#     julia --project=<TraitWorld> n156_failed_note_ends_block.jl
# project: TraitWorld
const PROG = normpath(joinpath(@__DIR__, "..", "w352-review", "prog"))
const PROJ = dirname(Base.active_project())
const CHILD = """
using TraitWorld
module RP; using TraitWorld; include(raw"$(joinpath(PROG, "pkgs", "RP", "src", "defs.jl"))"); end
using .RP: nsp, FW
fs(x::RP.Grow, y) = 1
const stop = Threads.Atomic{Bool}(false); const cur = Threads.Atomic{Int}(0)
for _ in 1:2
    Threads.@spawn begin
        last = 0
        while !stop[]; n = cur[]; n > last && (last = n; try Base.invokelatest(fs, FW(Val(n)), 1) catch end); GC.safepoint(); end
    end
end
function main()
    n = 0; values = String[]; other = 0; t0 = time()
    while time() - t0 < 10
        n += 1; g = Symbol(:g, n)
        Core.eval(Main, :(\$g(x) = nsp(FW(x))))
        Threads.atomic_xchg!(cur, n)
        try push!(values, string(n, ": ", Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; \$g(Val(\$n)); end)))) catch e
            occursin("ImplementError", string(typeof(e))) || (other += 1)
        end
    end
    println("RESULT ", n, " blocks, values returned ", length(values), ", other errors ", other, "; first ", first(values, 3))
end
main(); stop[] = true
"""
o = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no -t 3,0 --project=$PROJ -e $CHILD`; stderr = devnull)), String)
m = match(r"RESULT (\d+) blocks, values returned (\d+).*", o)
println("  ", m === nothing ? "no result: " * first(o, 300) : m.match)
m === nothing && error("n156_failed_note_ends_block: the child gave no result")
parse(Int, m[1]) >= 50 || error("n156_failed_note_ends_block: only $(m[1]) blocks: the gate tests nothing")
parse(Int, m[2]) == 0 || error("n156_failed_note_ends_block: $(m[2]) of $(m[1]) blocks returned a failed member's value")
println("n156_failed_note_ends_block: OK")
