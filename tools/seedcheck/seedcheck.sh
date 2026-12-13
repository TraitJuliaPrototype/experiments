#!/bin/bash
# seedcheck: a julia tree seeded from another (its usr/ copied, playbook §9) keeps, in usr/manifest/*, the uninstall lines
# of the tree it was copied from. When one of the seeded tree's install rules fires again (deps/tools/common.mk,
# symlink_install and the stdlib installs), make runs that uninstaller and deletes the SOURCE tree's link or directory
# (base/JuliaSyntax, the standard libraries). This lists each manifest that names another tree, and each tree whose
# base/JuliaSyntax link is missing; with --fix it rewrites the manifests to the tree's own path and makes the link again.
#     bash seedcheck.sh [--fix] <julia tree> [<julia tree> ...]
fix=0; [ "${1:-}" = --fix ] && { fix=1; shift; }
bad=0
for t in "$@"; do
  T=$(cd "$t" && pwd -P) || continue
  while IFS= read -r -d '' f; do
    for p in $(grep -o 'symlink-uninstaller [^ ]*' "$f" | awk '{print $NF}' | sort -u); do
      case "$p" in "$T"/*|"$T") ;; *)
        src=${p%/usr/share/julia/stdlib}; src=${src%/base}
        echo "$T: ${f#$T/} names $src"; bad=$((bad+1))
        [ $fix = 1 ] && sed -i "s|$src/|$T/|g; s|$src\$|$T|g" "$f" ;;
      esac
    done
  done < <(find "$T/usr/manifest" -type f -print0 2>/dev/null)
  if [ ! -e "$T/base/JuliaSyntax" ]; then
    d=$(ls -d "$T"/deps/scratch/JuliaSyntax-* 2>/dev/null | head -1)
    echo "$T: base/JuliaSyntax missing${d:+ (deps/scratch has $(basename "$d"))}"; bad=$((bad+1))
    [ $fix = 1 ] && [ -n "$d" ] && ln -s "$d" "$T/base/JuliaSyntax"
  fi
done
echo "seedcheck: $bad finding(s)$([ $fix = 1 ] && echo ', fixed')"
