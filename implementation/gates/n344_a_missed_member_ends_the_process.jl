# Gate (stage memr, E-1006, findings 1050, 1052, 1054, 1057; compiler §7.6). A member that a build missed ends the process, with the build's message and the exit code 1:
# no handler of the program catches it (`caughtset`, `caughtfun`), no task keeps it (`quiettask`), no exit hook runs after it (`exithook`), and what was printed before
# stays. It is so at a split at a set, at a `Callable`'s, and where a task starts. (Only evaluated code makes such a member here: a build sees every other.)
# What an opaque closure captures is counted (`opaque`, `opq2`, `oc1` to `oc3`). And the reading knows each kind of expression: another one stops the build with its name.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n344_a_missed_member_ends_the_process.jl
using Test, TraitWorld
const CC = Base.Compiler
const memr = joinpath(@__DIR__, "..", "memr"); const mem = joinpath(@__DIR__, "..", "mem"); const review = joinpath(mem, "review")
dir = mktempdir()
for f in (joinpath(memr, "missed.txt"), joinpath.(review, ("programs1.txt", "programs2.txt", "programs6.txt"))...); run(`$(Base.julia_cmd()) --startup-file=no $(joinpath(review, "split.jl")) $f $dir`); end
const missed = ("caughtset" => "Main.Animal", "caughtfun" => "Core.Callable{Tuple{Core.Int64}, Core.Int64}", "quiettask" => "a function that a task runs", "exithook" => "Main.Animal")
const right = ("opaque", "opq1", "opq2", "oc1", "oc2", "oc3", "oc4")
said = withenv("MEM" => "built", "MAXLOG" => "3000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(dir, p * ".jl") for p in (first.(missed)..., right...)])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
@testset "n344: a missed member" begin
    for (p, what) in missed
        text = get(parts, p, "")
        before = p == "caughtset" ? "before\\n" : ""
        @test contains(text, "$p: build accepted") && count("binary 1 \"$(before)fatal: the build of this program missed", text) == 2 && count(what, text) >= 2 && !contains(text, r"binary.*hook\\n") || (println(text); false)
    end
    for p in right
        text = get(parts, p, "")
        @test contains(text, "$p: build accepted") && count(r"^   same .*session 0 "m, text) == 2 || (println(text); false)
    end
end
@testset "n344: the last branch, asked in a process of its own" begin
    asked(call) = (o = IOBuffer(); p = run(pipeline(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -e "struct Dog; end; struct Pet{T}; x::T; end; loud(x) = 1; const S = Tuple{typeof(loud),Dog}; const A = Tuple{typeof(loud),Any}; try; $call; print(\"went on\"); catch; print(\"caught\"); end"`); stdout = o, stderr = o)); (p.exitcode, String(take!(o))))
    @test asked("Core._split_rest(S, A, loud, Dog())") == (0, "went on")
    for S in ("S", "Union{}")
        c, text = asked("Core._split_rest($S, A, loud, Pet(1))")
        @test c == 1 && startswith(text, "fatal: the build of this program missed a member of Any: a value of type ") && contains(text, "Pet{Int64}") && contains(text, "loud") && contains(text, "a fault of the build") && !contains(text, "caught")
    end
end
@testset "n344: the kinds of expression" begin
    # each kind that inferred code may hold is read, or is in the list of those that put no value anywhere
    read_ = (:call, :new, :splatnew, :new_opaque_closure, :foreigncall, :cfunction)
    not_inferred = (:invoke, :invoke_modify, :(&), :(=), :method, :const, :globaldecl, :global, :thunk, :export, :public, :latestworld)     # (made by the inliner; top-level code's; an assignment, which SSA form has not)
    @test setdiff(keys(CC.VALID_EXPR_HEADS), read_, CC.CLOSED_KEEPS_HEADS, not_inferred) == Set{Symbol}()
    f(x) = x
    ir = first(only(Base.code_ircode(f, (Any,); optimize_until = "CC: COMPACT_1")))
    result = CC.InferenceResult(Base.method_instance(f, (Any,))); result.result = Any
    CC.read_forgotten!(ir, result)
    CC.insert_node!(ir, 1, CC.NewInstruction(Expr(:a_new_kind, 1), Any)); ir = CC.compact!(ir)
    said = tempname()
    e = open(io -> redirect_stderr(() -> try; CC.read_forgotten!(ir, result); catch err; err; end, io), said, "w")
    @test e isa ErrorException && contains(e.msg, "does not know a kind of expression") && contains(read(said, String), "`a_new_kind`")
end
println("n344_a_missed_member_ends_the_process: OK")
