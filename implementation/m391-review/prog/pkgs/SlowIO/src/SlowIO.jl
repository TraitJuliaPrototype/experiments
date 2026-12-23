# a package whose `__init__` waits (a download, a server, a subprocess): it sleeps for SLOW s, in steps
module SlowIO
const DONE = Ref(false)
function __init__()
    ccall(:jl_generating_output, Cint, ()) == 0 || return
    for i in 1:round(Int, 10 * parse(Float64, get(ENV, "SLOW", "3"))); sleep(0.1); end
    DONE[] = true; nothing
end
end
