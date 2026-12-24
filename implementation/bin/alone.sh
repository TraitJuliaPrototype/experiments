#!/bin/bash
# alone.sh <bundle> <directory> <command…>: runs a command where the file system holds nothing but the bundle (/app), the
# directory (/work, the working directory) and the system's C library: a mount namespace of its own (bubblewrap), an empty
# environment, no network. FONTS=1 adds the system's fonts (/usr/share/fonts). EXTRA: more of bwrap's arguments.
L=(); for f in ld-linux-x86-64.so.2 libc.so.6 libm.so.6 libdl.so.2 libpthread.so.0 librt.so.1 libresolv.so.2 libutil.so.1; do L+=(--ro-bind "$(readlink -f /lib64/$f)" /lib64/$f); done
[ "${FONTS:-0}" = 1 ] && L+=(--ro-bind /usr/share/fonts /usr/share/fonts)
b=$(readlink -f "$1") d=$(readlink -f "$2"); shift 2
exec env -i $(command -v bwrap) --unshare-all --die-with-parent --proc /proc --dev /dev --tmpfs /tmp "${L[@]}" --ro-bind "$b" /app --bind "$d" /work --chdir /work ${EXTRA:-} "$@"
