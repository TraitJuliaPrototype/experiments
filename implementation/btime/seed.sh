set -u; R=/p/projects/coen/julia-trait-bound; J=$R/wt/wrap-julia; B=$R/wt/btime-julia; cd $J
t=$(date +%s)
# everything git ignores (the build's products), times kept; then the links and the manifests repointed
git ls-files --others --ignored --exclude-standard --directory > /p/tmp/hellmann/tw/btime/ign.txt; wc -l /p/tmp/hellmann/tw/btime/ign.txt
split -n l/8 /p/tmp/hellmann/tw/btime/ign.txt /p/tmp/hellmann/tw/btime/ign. 
xargs -a /p/tmp/hellmann/tw/btime/ign.txt -d '\n' -P 16 -n 1 sh -c 'cp -a --parents "$0" '$B'/ 2>/dev/null'
echo "copied $(( $(date +%s) - t )) s"
find $B/usr $B/base $B/stdlib $B/deps/scratch $B/julia -maxdepth 6 -type l -lname "$J*" 2>/dev/null | while read l; do ln -sfn "$(readlink "$l" | sed "s#$J#$B#")" "$l"; done
bash $R/wt/btime-exp/tools/seedcheck/seedcheck.sh --fix $B
find $B/usr $B/base $B/stdlib -maxdepth 7 -type l -lname "*wrap-julia*" | head; echo "done $(( $(date +%s) - t )) s"
