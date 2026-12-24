# The program: Lab's report of a file, or of its own sample.
using Lab
function (@main)(args::Vector{String})::Cint
    print(Core.stdout, report(isempty(args) ? TEXT : read(args[1], String)), '\n')
    return 0
end
