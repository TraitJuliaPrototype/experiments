#!/bin/bash
# real packages A, B (which do not know each other) and C (which uses both), each in the fully typed mode, precompiled; then a program: in a session, and trimmed.
#     onnode.sh … -- bash cases/three.sh <case dir under cases/>      The case dir holds A.jl, B.jl, C.jl, prog.jl (main(args)::Cint)
source "$(dirname "$0")/../common.sh"; c=$1; n=$(basename $c); D=$W/engrev-tmp/$n-$ENGINE; rm -rf $D; mkdir -p $D/env; H=$AH/cases/$c
uuid() { printf '%08x-0000-4000-8000-%012x' $((0x$(echo -n "$n$1" | md5sum | cut -c1-7))) 7; }
TWU=7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14
{ echo 'julia_version = "1.13.0"'; echo 'manifest_format = "2.0"'; echo; } > $D/env/Manifest.toml
echo "[deps]" > $D/env/Project.toml; echo "TraitWorld = \"$TWU\"" >> $D/env/Project.toml
for p in A B C; do [ -e $H/$p.jl ] || continue; N=${n^}$p; mkdir -p $D/$N/src; cp $H/$p.jl $D/$N/src/$N.jl; sed -i "s/\bA\b/${n^}A/g; s/\bB\b/${n^}B/g; s/\bC\b/${n^}C/g" $D/$N/src/$N.jl
  deps=$(cat $H/$p.deps 2>/dev/null || { [ $p = C ] && echo "A B"; }); { echo "name = \"$N\""; echo "uuid = \"$(uuid $p)\""; echo 'version = "0.1.0"'; echo "[deps]"; echo "TraitWorld = \"$TWU\""; for d in $deps; do echo "${n^}$d = \"$(uuid $d)\""; done; } > $D/$N/Project.toml
  echo "$N = \"$(uuid $p)\"" >> $D/env/Project.toml; { echo "[[deps.$N]]"; echo "deps = [$(for d in $deps; do echo -n "\"${n^}$d\", "; done)\"TraitWorld\"]"; echo "path = \"$D/$N\""; echo "uuid = \"$(uuid $p)\""; echo 'version = "0.1.0"'; echo; } >> $D/env/Manifest.toml; done
cat >> $D/env/Manifest.toml <<M
[[deps.TraitWorld]]
deps = ["Dates", "LinearAlgebra"]
path = "$LIB"
uuid = "$TWU"
version = "0.2.0"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.13.0"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.30+0"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.3.0+1"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.libblastrampoline_jll]]
deps = ["Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.15.0+0"
M
sed "s/\bA\b/${n^}A/g; s/\bB\b/${n^}B/g; s/\bC\b/${n^}C/g" $H/prog.jl > $D/prog.jl
header; X="$JT/julia -t 1 --startup-file=no --history-file=no --project=$D/env"
for p in A B C; do [ -e $H/$p.jl ] && { echo "== load ${n^}$p"; $X -e "using ${n^}$p" 2>&1 | grep -v '^ *@\|^ *\[[0-9]\|Stacktrace\|^in expression\|Precompiling\|^$\|LoadError: The\|dependency had\|^[┌│└]' | cut -c1-700 | head -${LINES_:-14}; }; done
echo "== session"; $X -e "using TraitWorld; include(\"$D/prog.jl\"); r = fully_typed(main, (Vector{String},)); println(\"program fully typed: \", isfullytyped(r)); isfullytyped(r) || println(first(sprint(show, MIME\"text/plain\"(), r), 1500)); println(\"main returns \", main(String[]))" 2>&1 | grep -v '^ *@\|^ *\[[0-9]\|^in expression\|^$\|^[┌│└]' | cut -c1-400 | head -30
[ -n "$NOTRIM" ] && exit
T=$JT; L=$T/usr/lib; [ -e $L/julia/sys.so ] || L=$T/lib; S=$T/test/trimming/juliac-buildscript.jl; [ -e $S ] || S=$T/contrib/juliac/juliac-buildscript.jl
$X -J $L/julia/sys.so --output-o $D/o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $S $D/prog.jl --output-exe true > $D/build 2>&1; echo "== trimmed build: exit $?, errors $(grep -c '^Error #' $D/build), warnings $(grep -c '^Warning #' $D/build)"; grep -A6 '^Error #' $D/build | head -20 | cut -c1-300
[ -s $D/o.a ] || { grep -v '^ *@\|^ *\[[0-9]\|^in expr' $D/build | tail -5 | cut -c1-400; exit; }
f=$($T/julia --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs); cc -o $D/exe -Wl,--whole-archive $D/o.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $(eval echo $f) -ljulia-internal > $D/link 2>&1 || tail -3 $D/link
$D/exe > $D/out 2>&1; echo "== the binary: exit $?"; head -12 $D/out | cut -c1-300
