# gen.py <out dir> <n>... : the packages and scripts of ../ftb/p2/gen.py, and the program's own modules as a package: FTA<n> (plain: PTA<n>), with its script app<n>.jl (plainapp<n>.jl)
import sys, os, subprocess, uuid
H=os.path.dirname(os.path.abspath(__file__)); P2=f"{H}/../ftb/p2"; out=sys.argv[1]; subprocess.check_call([sys.executable,f"{P2}/gen.py",out,*sys.argv[2:]])
for n in map(int,sys.argv[2:]):
    for plain in (False,True):
        lib,app,script,mine=(f"PTP{n}",f"PTA{n}",f"plain{n}.jl",f"plainapp{n}.jl") if plain else (f"FTP{n}",f"FTA{n}",f"prog{n}.jl",f"app{n}.jl")
        body,main=open(f"{out}/{script}").read().split("function (@main)(args")
        d=f"{out}/{app}/src"; os.makedirs(d,exist_ok=True); u=lambda x: uuid.uuid5(uuid.NAMESPACE_DNS,x)
        tw="" if plain else 'TraitWorld = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"\n'
        open(f"{out}/{app}/Project.toml","w").write(f'name = "{app}"\nuuid = "{u(app)}"\nversion = "0.1.0"\n\n[deps]\n{lib} = "{u(lib)}"\n{tw}')
        open(f"{d}/{app}.jl","w").write(f"module {app}\n{body}function appmain(args{main}end\n")
        open(f"{out}/{mine}","w").write(f"using {app}\nfunction (@main)(args::Vector{{String}})::Cint\n    return {app}.appmain(args)\nend\n")
