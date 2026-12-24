# a plain program, no library: an error leaves main; a log message
function (@main)(args::Vector{String})::Cint
    @warn "nothing of this prints in a trimmed binary"
    length(args) > 5 && return 0
    throw(ArgumentError("no such column"))
end
