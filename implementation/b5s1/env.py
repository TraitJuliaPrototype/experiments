# the demo environment (../w156/env_demo) with the library of LIB, written to <out>
import sys,re,os
src,lib,out,root=sys.argv[1:5]
os.makedirs(out,exist_ok=True)
for f in ("Project.toml","Manifest.toml"):
    s=open(f"{src}/{f}").read()
    s=s.replace('"../../../../TraitWorld"',f'"{lib}"')
    s=s.replace('"../../TraitWorld"',f'"{lib}"'); s=re.sub(r'"\.\./(CSV|DataFrames|Tables)"',rf'"{root}/forks/\1"',s)
    s=re.sub(r'"\.\./\.\./\.\./\.\./',f'"{root}/',s)
    open(f"{out}/{f}","w").write(s)
