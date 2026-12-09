# E-568 probe: which stream the trimmed binary's `stdout` holds (printed through Core.stdout); built with TRIM=unsafe-warn
kind(s) = s isa Base.TTY ? "TTY" : s isa IOStream ? "IOStream" : s isa Base.PipeEndpoint ? "PipeEndpoint" :
          s isa Base.CoreSTDOUT ? "CoreSTDOUT" : s isa Base.CoreSTDERR ? "CoreSTDERR" : s isa IOContext ? "IOContext" : "other"
function probe(args::Vector{String})
    println(Core.stdout, "stdout ", kind(stdout), " stderr ", kind(stderr), " stdin ", kind(stdin))
    return 0
end
(@main)(args::Vector{String})::Cint = Cint(probe(args))
