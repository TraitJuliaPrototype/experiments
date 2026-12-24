# rounds.jl: the rounds of a check, each with its time and how much code it inferred: the check's function again, from its
# source, with a clock in it (the first call of each check is left out: the function is compiled there)
include(joinpath(@__DIR__, "session.jl"))
src = read(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "Compiler", "src", "typeinfer.jl"), String)
i = findfirst("function closed_check(mis::Vector{Any}, world::UInt, overlay", src); j = findnext("\nend\n", src, last(i))
f = src[first(i):last(j)]
clock(what) = "Core.println(\"   \", $what, \" \", div(_time_ns() - tclock, 1000), \" us, own \", length(owner.codes), \", readers \", length(owner.opinsts)); tclock = _time_ns();"
f = replace(f, "        rounds = 0\n" => "        rounds = 0; tclock = _time_ns();\n")
f = replace(f, "            union!(owner.opinsts, closed_tables().operation_instances)\n            closed_note_used!(codeinfos)\n" =>
  "            union!(owner.opinsts, closed_tables().operation_instances)\n" * clock("\"inferred\"") * "\n            closed_note_used!(codeinfos)\n" * clock("\"walked\"") * "\n")
f = replace(f, "            closed_invalidate_callers!(codeinfos, stale, world, owner)\n        end\n" => "            closed_invalidate_callers!(codeinfos, stale, world, owner)\n" * clock("\"ended\"") * "        end\n")
f = replace(f, "        errors, parents = Core._call_in_world" => clock("\"decided\"") * "\n        errors, parents = Core._call_in_world")
f = replace(f, "        closed_keep!(owner)\n" => clock("\"verified\"") * "\n        closed_keep!(owner)\n" * clock("\"kept\"") * "\n")
Core.eval(CC, Meta.parse(f))
# (the library asks the compiler in the world where Julia's image ends: here in the latest)
Core.eval(TW, :(function _in_compiler(f, world::UInt, args...)
    mq = ccall(:jl_set_membership_query_world, UInt, (UInt,), world)
    try; return Core._call_in_world(Base.get_world_counter(), f, args...); finally; ccall(:jl_set_membership_query_world, UInt, (UInt,), mq); end
end))
for (what, sig) in ("the target" => M1, "second" => M2, "the target" => M1, "second" => M2, "the target" => M1)
    println(what); println("  ", ask(sig)[2], " ms")
end
