# W-194 review (item 2): the tree's own `test/trimming/juliac-buildscript.jl`, run after the queue's report is
# redefined to print every instance an invoke named (followed or left), with its signature's depth (by `next`'s
# `signature_depth`) and the instance whose code named it. `activate_codegen!` makes the build's compiler run in this
# world, where the redefinition stands; nothing else of the compiler is changed. (Used as DRIVER by ../ode_build.sh.)
const _RV_CC = Base.Compiler
function _rv_sigdepth(@nospecialize(t), d::Int = 0)
    d > 32 && return d
    t isa Union && return max(_rv_sigdepth(t.a, d), _rv_sigdepth(t.b, d))
    t isa UnionAll && return _rv_sigdepth(t.body, d)
    Base.isvarargtype(t) && return _rv_sigdepth(Base.unwrapva(t), d)
    t isa DataType || return d
    m = d
    for p in t.parameters
        m = max(m, _rv_sigdepth(p, d + 1))
    end
    return m
end
@eval _RV_CC function report_named_instances(queue::CompilationQueue)
    isempty(queue.named) && return nothing
    Core.println(Core.stderr, "QUEUE named ", length(queue.named))
    for (_, r) in queue.named
        r = r::SimpleVector
        mi = r[1]::MethodInstance
        Core.println(Core.stderr, "  NAMED ", r[4]::Bool ? "followed" : "left", " depth ", Main._rv_sigdepth(mi.specTypes),
                     " | ", mi.def, " | ", mi.specTypes, " | by ", r[2])
    end
    return nothing
end
_RV_CC.activate_codegen!()
# (the tree's script, named by ode_build.sh: Sys.BINDIR is not set before that script's `Sys.__init__()`)
include(ENV["RV_BUILDSCRIPT"])
