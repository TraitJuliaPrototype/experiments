# The library's test files one by one, each in a module of its own as runtests.jl does, continuing past a failing
# file, so that one failure does not hide the files after it; a summary line per file.
#     julia --project=<library tree> libtests.jl <library tree>
const T = joinpath(abspath(ARGS[1]), "test")
src = read(joinpath(T, "runtests.jl"), String)
files = [m.captures[1] for m in eachmatch(r"\"([a-z_]+\.jl)\"", src)]
res = String[]
for f in files
    ok = try
        Base.include(Module(Symbol(splitext(f)[1])), joinpath(T, f)); true
    catch e
        println("ERROR in $f: ", first(sprint(showerror, e), 300)); false
    end
    push!(res, "$(ok ? "PASS" : "FAIL") $f")
end
println.(res)
println("files: ", count(startswith("PASS"), res), " passed, ", count(startswith("FAIL"), res), " failed")
