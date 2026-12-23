# a package whose `__init__` computes for SLOW s
module SlowSpin
const DONE = Ref(false)
function __init__()
    ccall(:jl_generating_output, Cint, ()) == 0 || return
    t = time(); s = parse(Float64, get(ENV, "SLOW", "3")); while time() - t < s; GC.safepoint(); end
    DONE[] = true; nothing
end
end
