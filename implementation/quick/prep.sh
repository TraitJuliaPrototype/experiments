#!/bin/bash
# prep.sh: the program as three sources in wt/quick-work: a script (decay.jl), a package (Decay/) with a workload that runs it, its data
source $(dirname $0)/env.sh; D=$W/proj; rm -rf $D; mkdir -p $D/Decay/src
cp $Q/../ux1/data/*.csv $W/
python3 - $Q/../sch/sessions/target.jl $W/decay.jl $D/Decay/src/Decay.jl <<'P'
import sys,re
src=open(sys.argv[1]).read(); parts=re.split(r'^#-- ',src,flags=re.M)[1:]
want=['1 using','1 the schema, stated','2 histogram','3 the fit: a function','4 the right-hand side','4 the simulation: a function','5 the figure','5 ','7 one function of a path','7 a main']
out=[]
for p in parts:
    name,body=p.split('\n',1)
    if name in ('1 using','1 the schema, stated','2 histogram','3 the fit: a function','4 the right-hand side','4 the simulation: a function','7 one function of a path','7 a main') or 'function fitplot' in body: out.append(body.rstrip())
s='\n'.join(out)+'\n'; open(sys.argv[2],'w').write(s)
open(sys.argv[3],'w').write('module Decay\n'+s+'''
# without a run: what `main` reaches by its types
ccall(:jl_generating_output, Cint, ()) == 1 && get(ENV, "NOWORK", "") != "" && precompile(main, (Vector{String},))
# the workload: what the session ran, on a sample beside the package (its compiled code goes into the image)
if ccall(:jl_generating_output, Cint, ()) == 1 && get(ENV, "NOWORK", "") == ""
    let d = mktempdir(), f = get(ENV, "SAMPLE", "")
        cp(f, joinpath(d, "s.csv")); cd(d) do
            redirect_stdout(devnull) do; main(["s.csv"]); redirect_stderr(() -> main(["none.csv"]), devnull); end
        end
    end
end
end
''')
P
cat > $D/Decay/Project.toml <<'P'
name = "Decay"
uuid = "5d0c3b9e-7f14-4f6e-8a21-7a3c1e529b4d"
version = "0.1.0"
[deps]
P
sed -n '/^\[deps\]/,/^$/p' $X/work/Project.toml | tail -n +2 | grep = >> $D/Decay/Project.toml; echo 'Statistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"' >> $D/Decay/Project.toml
{ sed -n '1,/^\[sources\]/p' $X/work/Project.toml | sed 's/^\[deps\]/[deps]\nDecay = "5d0c3b9e-7f14-4f6e-8a21-7a3c1e529b4d"\nStatistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"/'; echo "Decay = {path = \"Decay\"}"; sed -n '/^\[sources\]/,$p' $X/work/Project.toml | tail -n +2 | sed "s#\.\./#$X/#"; } | awk '!s[$0]++ || /^$/' > $D/Project.toml
cat $D/Project.toml; $J --project=$D -e 'using Pkg; Pkg.resolve()' 2>&1 | tail -3
