# Gate n206 (compiler §10.4): what an interrupt left behind in plain Julia. (1) A top-level block that is interrupted while it is
# inferred leaves code that the JIT has emitted and never compiles, held by the address of its CodeInstance: that stays alive, or a
# block made later at its address runs the interrupted one's code (m391/prog/stale.jl shows it, by chance; here the block's module
# is seen to live as long as the entry). A block that ran is released. (2) A package's load that is interrupted once its image is
# restored (by the hook the runtime calls there) can be made again: the image is not restored a second time. (3) An exit
# by a signal (a precompile worker's SIGINT) waits while a state is held half done: its hooks could wait for that state for ever.
# No member is used.
include(joinpath(@__DIR__, "util.jl")); Base.exit_on_sigint(false)
const ON = Ref(false)
@generated gen206(::Val{k}) where {k} = (ON[] && sigint!(); k)
const OUT = Ref{Any}(nothing)
const MODS = WeakRef[]
# a block in a module of its own, which only the block's code holds; whether it was interrupted, and its value
@noinline function run206(k)
    m = Module(:Block206, false, false); push!(MODS, WeakRef(m)); OUT[] = nothing
    ex = Expr(:block, :(local s = 0), :(for i in $(1:3); s = $(+)(s, $(gen206)($(Val(k)))); end), :($(setindex!)($OUT, s)))
    return interrupted(() -> Core.eval(m, ex)), OUT[]
end
alive() = (GC.gc(); GC.gc(); count(w -> w.value !== nothing, MODS))
run206(1) == (false, 3) || fails("n206: a block gives ", OUT[])
empty!(MODS); ON[] = true
for k in 101:103; run206(k) == (true, nothing) || fails("n206: block $k is not interrupted: ", OUT[]); end
ON[] = false
alive() == 3 || fails("n206: of 3 interrupted blocks, the JIT holds the address of ", 3 - alive(), " that are collected")
empty!(MODS)
for k in 201:260; run206(k) == (false, 3k) || fails("n206: after interrupted blocks, block $k gives ", OUT[]); end
alive() == 0 || fails("n206: of 60 blocks that ran, kept: ", alive())
const LOADS = Ref(0)
image_hook(ms, name) = (LOADS[] += 1; LOADS[] == 1 && sigint!(); ms)
LOADS[] = 1; image_hook(Any[], ""); LOADS[] = 0
ccall(:jl_set_image_methods_hook, Cvoid, (Any,), image_hook)
stopped = interrupted(() -> Core.eval(Main, :(using Tar)))
LOADS[] > 0 || fails("n206: no image was restored")
r = try; Core.eval(Main, :(using Tar; Tar.create isa Function)); catch e; e; end # (a second restore of the image: a crash)
r === true || fails("n206: after an interrupted load, the load again: ", r)
stopped || fails("n206: the interrupt does not reach the load")
const CHILD = """
const WHOLE = Ref(false); hook() = println("the hook sees the state ", WHOLE[] ? "whole" : "half done"); precompile(hook, ()); atexit(hook)
function step()
    Base.sigatomic_begin(); ccall(:kill, Cint, (Cint, Cint), getpid(), 2)
    t = time(); while time() - t < 0.5; end
    WHOLE[] = true; Base.sigatomic_end()
end
Base.exit_on_sigint(true); step(); sleep(20); println("no exit")
"""
seen = readchomp(ignorestatus(pipeline(`timeout -k 5 60 $(Base.julia_cmd()) --startup-file=no -e $CHILD`; stderr = devnull)))
seen == "the hook sees the state whole" || fails("n206: an exit by a signal in a held state: ", seen)
println("n206_interrupted_block_and_load: OK")
