# E-568 probe: hello.jl with base/terminfo.jl's typed directory list redefined by the script (before the rebuild)
@eval Base begin

function find_terminfo_file(term::String)
    isempty(term) && return
    chr, chrcode = string(first(term)), string(Int(first(term)), base=16)
    terminfo_dirs = if haskey(ENV, "TERMINFO")
        [ENV["TERMINFO"]]
    elseif isdir(joinpath(homedir(), ".terminfo"))
        [joinpath(homedir(), ".terminfo")]
    else
        String[]
    end
    # (each directory a `String`: `replace` over the split's substrings with a `String` would make the list's
    # elements `AbstractString`, which a trimmed program that writes to a terminal cannot convert back)
    haskey(ENV, "TERMINFO_DIRS") &&
        for d in split(ENV["TERMINFO_DIRS"], ':')
            push!(terminfo_dirs, isempty(d) ? "/usr/share/terminfo" : String(d))
        end
    push!(terminfo_dirs, normpath(Sys.BINDIR, DATAROOTDIR, "julia", "terminfo"))
    Sys.isunix() &&
        push!(terminfo_dirs, "/etc/terminfo", "/lib/terminfo", "/usr/share/terminfo")
    for dir in terminfo_dirs
        if isfile(joinpath(dir, chr, term))
            return joinpath(dir, chr, term)
        elseif isfile(joinpath(dir, chrcode, term))
            return joinpath(dir, chrcode, term)
        elseif isfile(joinpath(dir, lowercase(chr), lowercase(term)))
            # The vendored terminfo database is fully lowercase to avoid issues on
            # case-sensitive filesystems. On Unix-like systems, terminfo files with
            # different cases are hard links to one another, so this is still
            # correct for non-vendored terminfo, just redundant.
            return joinpath(dir, lowercase(chr), lowercase(term))
        end
    end
    return nothing
end
end
# E-568: a plain `println` in a trimmed program; built by juliac
function hello(args::Vector{String})
    println("x")
    println(stderr, "e")
    return 0
end
(@main)(args::Vector{String})::Cint = Cint(hello(args))
