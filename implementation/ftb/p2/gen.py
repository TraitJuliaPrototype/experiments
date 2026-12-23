# gen.py <out dir> <n>... : the package FTP<n> of n blocks (block.jl.in) and its program prog<n>.jl (prog.jl.in); the plain twins PTP<n>, plain<n>.jl
import sys, os, uuid
H=os.path.dirname(os.path.abspath(__file__)); out=sys.argv[1]
def fill(t,i,n,pkg):
    k=i%4   # the blocks' structs differ in their number of fields
    return (t.replace("@FIELDS@","".join(f"\n    q{j}::Float64" for j in range(k))).replace("@INITS@",", 0.0"*k)
             .replace("@KEEPS@","".join(f", b.q{j}" for j in range(k))).replace("@I@",str(i)).replace("@N@",str(n)).replace("@PKG@",pkg))
for n,plain in ((int(x),q) for x in sys.argv[2:] for q in (False,True)):
    B,P=(open(f"{H}/{x}").read() for x in (("block-plain.jl.in","prog-plain.jl.in") if plain else ("block.jl.in","prog.jl.in")))
    pkg=f"PTP{n}" if plain else f"FTP{n}"; tw="" if plain else "using TraitWorld\n"; d=f"{out}/{pkg}/src"; os.makedirs(d,exist_ok=True)
    u=uuid.uuid5(uuid.NAMESPACE_DNS,pkg)
    open(f"{out}/{pkg}/Project.toml","w").write(f'name = "{pkg}"\nuuid = "{u}"\nversion = "0.1.0"\n'+('' if plain else '\n[deps]\nTraitWorld = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"\n'))
    open(f"{d}/{pkg}.jl","w").write(f"module {pkg}\n{tw}"+"".join(fill(B,i,n,pkg) for i in range(1,n+1))+"end\n")
    calls="".join(f'    println(Core.stdout, {pkg}.B{i}.runblock(text, 100))\n    println(Core.stdout, P{i}.runprog(text, 100))\n' for i in range(1,n+1))
    open(f"{out}/{'plain' if plain else 'prog'}{n}.jl","w").write(f"{tw}using {pkg}\n"+"".join(fill(P,i,n,pkg) for i in range(1,n+1))
        +f'function (@main)(args::Vector{{String}})::Cint\n    text = "a,1.0,2.0,1.5\\nb,0.5,-1.0,2.0\\na,0.1,0.2,0.3\\n"\n{calls}    return 0\nend\n')
    # the package's own entries, at types the package knows, and no block of the program: what could be compiled when the package is
    if not plain:
        calls="".join(f'    println(Core.stdout, {pkg}.B{i}.runblock(text, 100))\n    println(Core.stdout, {pkg}.B{i}.energy({pkg}.B{i}.addforce!({pkg}.B{i}.readworld(text), {pkg}.B{i}.Drag{i}(0.2))))\n' for i in range(1,n+1))
        open(f"{out}/own{n}.jl","w").write(f'{tw}using {pkg}\nfunction (@main)(args::Vector{{String}})::Cint\n    text = "a,1.0,2.0,1.5\\nb,0.5,-1.0,2.0\\na,0.1,0.2,0.3\\n"\n{calls}    return 0\nend\n')
