# Open issue 302: a package whose precompile statement reaches JuliaLang/julia#57873's recursion (a tuple that grows in
# length at each step). Its package image is written by `compile_and_emit_native`, through `typeinf_ext_toplevel`.
module PkgTT
function tt(a::Vector{String}, pref)
    ret = String[]
    for j in a
        append!(ret, tt(a[2:end], (pref..., "")))
    end
    return ret
end
precompile(tt, (Vector{String}, Tuple{String}))
end
