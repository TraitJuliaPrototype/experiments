#!/bin/bash
# E-905 (a): what the model (the abstract type put to `Any`) is worth against the stage's build, from the two full
# outputs of flips.jl on the stage's build (labels std-fix-trait and std-fix-model: run both first; the committed pair
# files are cut). Run on the login node; seconds.
#     bash compare_model.sh > logs/flips-model-vs-build.log
L=$(cd "$(dirname "$0")" && pwd)/logs
key() { awk -F' \\| ' -v c="$2" '$1==c && $2 ~ /plain Julia calls/ {print $3" | "$4" | "$5}' "$1" | sed -E 's/ [A-Za-z0-9_.]+\.jl:[0-9]+//g' | LC_ALL=C sort -u; }
for c in flip unordered; do
  key $L/flips-std-fix-trait.txt $c > ${TMPDIR:-/tmp}/s475c.$$.b; key $L/flips-std-fix-model.txt $c > ${TMPDIR:-/tmp}/s475c.$$.m
  echo "$c, where plain Julia calls the union's method: build $(wc -l < ${TMPDIR:-/tmp}/s475c.$$.b), model $(wc -l < ${TMPDIR:-/tmp}/s475c.$$.m), both $(LC_ALL=C comm -12 ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m | wc -l), build only $(LC_ALL=C comm -23 ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m | wc -l), model only $(LC_ALL=C comm -13 ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m | wc -l)"
  LC_ALL=C comm -13 ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m | cut -c1-260 | sed 's/^/    model only: /' | head -12
  LC_ALL=C comm -23 ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m | cut -c1-260 | sed 's/^/    build only: /' | head -12
done
rm -f ${TMPDIR:-/tmp}/s475c.$$.b ${TMPDIR:-/tmp}/s475c.$$.m
