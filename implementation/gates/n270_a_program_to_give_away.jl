# Gate (stage bin, E-975, finding 741; traits §16): `make_executable(main, path; bundle = true)` writes a directory that runs
# where neither this Julia nor its depot is found.
# - the program calls a library of a JLL package (Libiconv_jll); its bundle is moved and run with an empty environment,
#   then with a depot and a library path that lead elsewhere: the session's output, and each library it maps is the
#   bundle's or glibc's (or the system's libstdc++, which Julia's loader prefers where it is newer);
# - the bundle holds neither LLVM nor the code generator;
# - control: the same program without `bundle` stops where the depot is not found, and its build says in one line what it needs.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n270_a_program_to_give_away.jl
using Test
if get(ENV, "N270_CHILD", "") != "1"
    env = normpath(joinpath(@__DIR__, "..", "w135", "env_jll"))          # it holds Libiconv_jll
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`,
                                 "N270_CHILD" => "1", "JULIA_LOAD_PATH" => "@:$env:@stdlib"); stdout = stdout, stderr = stderr))
    @test ok
    ok && println("n270_a_program_to_give_away: OK")
    exit(ok ? 0 : 1)
end

using TraitWorld
dir = mktempdir()
write(joinpath(dir, "program.jl"), """
using Libiconv_jll
# a text from UTF-8 to Latin-1, by the library
function latin1(s::String)
    cd = ccall((:libiconv_open, libiconv), Ptr{Cvoid}, (Cstring, Cstring), "ISO-8859-1", "UTF-8")
    out = zeros(UInt8, sizeof(s))
    from, left = Ref(pointer(s)), Ref{Csize_t}(sizeof(s))
    to, room = Ref(pointer(out)), Ref{Csize_t}(length(out))
    GC.@preserve s out ccall((:libiconv, libiconv), Csize_t, (Ptr{Cvoid}, Ptr{Ptr{UInt8}}, Ptr{Csize_t}, Ptr{Ptr{UInt8}}, Ptr{Csize_t}), cd, from, left, to, room)
    ccall((:libiconv_close, libiconv), Cint, (Ptr{Cvoid},), cd)
    return out[1:length(out)-Int(room[])]
end
function main(args::Vector{String})
    for a in args
        println(Core.stdout, a, ": ", join(latin1(a), " "))
    end
    return 0
end
""")
include(joinpath(dir, "program.jl"))
const ARGUMENTS = ["Größe", "plain"]
expected = "Größe: 71 114 246 223 101\nplain: 112 108 97 105 110\n"

@testset "n270: a bundle runs elsewhere" begin
    exe = make_executable(main, joinpath(dir, "sizes"); bundle = true)
    @test exe == joinpath(dir, "sizes", "bin", "sizes")
    root = joinpath(mktempdir(), "moved")
    mv(joinpath(dir, "sizes"), root)
    prog = joinpath(root, "bin", "sizes")
    @test read(setenv(`$prog $ARGUMENTS`, String[]), String) == expected
    # another machine's Julia and modules
    wrong = mktempdir()
    foreach(l -> write(joinpath(wrong, l), "no library"), ("libiconv.so.2", "libmpfr.so.6", "libgmp.so.10", "libz.so.1"))
    err = IOBuffer()
    out = read(pipeline(setenv(`$prog $ARGUMENTS`, ["JULIA_DEPOT_PATH=/nonexistent", "LD_LIBRARY_PATH=$wrong", "LD_DEBUG=files"]); stderr = err), String)
    @test out == expected
    mapped = [m[1] for m in eachmatch(r"calling init: (\S+)", String(take!(err)))]
    elsewhere = filter(l -> !startswith(normpath(l), root) && !(basename(l) in (TraitWorld._SYSTEM_LIBRARIES..., "libstdc++.so.6")), mapped)
    @test length(mapped) > 10 && isempty(elsewhere)
    files = [f for (_, _, fs) in walkdir(root) for f in fs]
    @test !any(contains(r"libLLVM|libjulia-codegen"), files) && any(startswith("libiconv.so"), files)
end

@testset "n270: control, without a bundle" begin
    exe = @test_logs (:info, r"^sizes runs only with this Julia, .*`bundle = true`[^\n]*$") make_executable(main, joinpath(dir, "sizes"))
    @test read(`$exe $ARGUMENTS`, String) == expected
    @test !success(setenv(`$exe $ARGUMENTS`, ["JULIA_DEPOT_PATH=/nonexistent"]))
end
