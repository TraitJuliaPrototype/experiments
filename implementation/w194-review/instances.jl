# W-194 review (E-624, item 3): every code instance in a fresh process, after loading the packages named (none: the
# system image alone), one line each: the method, the instance's signature, the owner, the policy (facts or plain)
# and whether it has machine code. Sorted, so the lists of two Julia trees can be compared line by line: what the
# system image and a package image keep. Each line says whether the code instance came from an image (`image true`) or
# was made in this process (the script's own compiles).
#     julia --startup-file=no [--project=<env>] instances.jl <out file> [package ...]
for p in ARGS[2:end]
    @eval using $(Symbol(p))
end
const CC = Base.Compiler
facts(ci) = isdefined(CC, :ci_policy_facts) ? CC.ci_policy_facts(ci) : false
# whether the code instance was loaded from an image (the system image or a package image), not made in this process
fromimage(ci) = CC.ci_from_image(ci)
lines = String[]
Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance || continue
        isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            push!(lines, string(mi.specTypes, " | owner ", ci.owner === nothing ? "-" : string(typeof(ci.owner)),
                                " | facts ", facts(ci), " | native ", ci.invoke != C_NULL, " | image ", fromimage(ci)))
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
end
sort!(lines)
open(ARGS[1], "w") do io
    for l in lines
        println(io, l)
    end
end
println("instances.jl: ", length(lines), " code instances, packages ", join(ARGS[2:end], " "), "; julia ",
        Base.GIT_VERSION_INFO.commit_short)
