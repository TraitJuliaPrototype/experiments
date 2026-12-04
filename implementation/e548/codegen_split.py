# E-548: the code-generation samples of a profile (<out>.folded.gz), by stage: Julia's emission of LLVM IR,
# LLVM's optimization pipeline, machine code (instruction selection, register allocation, emission), linking
# into the JIT, other. The stage is the outermost matching frame from the codegen entry inward.
# Usage: python3 codegen_split.py logs/A1-64bd.folded.gz
import sys, gzip, collections
def stage(fr):
    for f in fr:
        l = f.lower()
        if "selectiondag" in l or "isel" in l or "regalloc" in l or "asmprinter" in l or "machinefunction" in l or "machinepass" in l or "codegenprepare" in l or "targetpassconfig" in l or "mcobjectstreamer" in l or "llvmtargetmachine" in l or "addpassestoemit" in l or "machineinstr" in l:
            return "machine code (LLVM backend)"
        if "passmanager" in l and ("run" in l) and "machine" not in l and "legacy" not in l:
            return "LLVM optimization passes"
        if "optimizemodule" in l or "optimizerT" in l or "buildperModule" in l.lower() or "newpm" in l or "jloptimizer" in l:
            return "LLVM optimization passes"
        if "objectlinkinglayer" in l or "rtdyldobjectlinkinglayer" in l or "jitlink" in l or "jl_add_to_ee" in l or "jitdylib" in l or "runtimedyld" in l:
            return "linking into the JIT"
    for f in fr:
        if f.startswith(("emit_", "jl_emit", "_jl_compile_codeinst", "jl_compile_codeinst")) or "emit_function" in f:
            return "Julia emits LLVM IR"
    return "other codegen"
cg = ("llvm", "jl_emit", "emit_", "jl_compile_codeinst", "_jl_compile", "jl_generate_fptr", "jl_add_to_ee", "jl_link_global")
c = collections.Counter(); n = 0; tot = 0
for line in gzip.open(sys.argv[1], "rt"):
    st, k = line.rsplit(" ", 1); k = int(k); fr = st.split(";"); tot += k
    if not any(f.lower().startswith(cg) or "llvm" in f.lower() for f in fr): continue
    n += k; c[stage(fr)] += k
print(f"{sys.argv[1]}: {n} of {tot} samples in code generation")
for s, k in c.most_common(): print(f"  {k:6d} {100*k/n:5.1f} %  {s}")
