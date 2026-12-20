#!/usr/bin/env python3
"""A run under a time and a memory limit (W-195a, W-195b). See lim.sh."""
import os, sys, time, signal, subprocess

POLL = float(os.environ.get('LIM_POLL', '0.1'))   # seconds between two reads of the process tree
PAGE = os.sysconf('SC_PAGE_SIZE')


def children(pid):
    out = []
    try:
        for t in os.listdir('/proc/%d/task' % pid):
            try:
                with open('/proc/%d/task/%s/children' % (pid, t)) as f:
                    out += [int(x) for x in f.read().split()]
            except OSError:
                pass
    except OSError:
        pass
    return out


def tree(pid):
    """pid and all its descendants, by parent links (a child in a session of its own is included)."""
    seen = [pid]; todo = [pid]
    while todo:
        p = todo.pop()
        for c in children(p):
            if c not in seen:
                seen.append(c); todo.append(c)
    return seen


def rss_kb(pids):
    s = 0
    for p in pids:
        try:
            with open('/proc/%d/statm' % p) as f:
                s += int(f.read().split()[1]) * PAGE // 1024
        except (OSError, ValueError, IndexError):
            pass
    return s


def kill_tree(pid, known):
    """TERM the tree, wait up to 3 s, then KILL it and every process seen during the run that still exists."""
    pids = set(tree(pid)) | known
    for sig, wait in ((signal.SIGTERM, 3.0), (signal.SIGKILL, 0.0)):
        for p in list(pids):
            try:
                os.kill(p, sig)
            except OSError:
                pass
        t = time.time()
        while wait and time.time() - t < wait:
            if not any(os.path.exists('/proc/%d' % p) and not _zombie(p) for p in pids):
                return
            time.sleep(0.1)
        pids |= set(tree(pid))


def _zombie(p):
    try:
        with open('/proc/%d/stat' % p) as f:
            return f.read().rsplit(')', 1)[1].split()[0] == 'Z'
    except OSError:
        return True


def main():
    a = sys.argv[1:]
    secs = float(a[0]); gb = float(a[1]); a = a[2:]
    if a and a[0] == '--':
        a = a[1:]
    limkb = gb * 1024 * 1024
    proc = subprocess.Popen(a)
    known = set([proc.pid]); peak = 0; why = None; t0 = time.time()

    def on_term(sig, frm):
        kill_tree(proc.pid, known)
        sys.exit(143)
    signal.signal(signal.SIGTERM, on_term)
    while proc.poll() is None:
        time.sleep(POLL)
        t = tree(proc.pid)
        known.update(t)
        r = rss_kb(t)
        peak = max(peak, r)
        if time.time() - t0 >= secs:
            why = 'time'; break
        if r >= limkb:
            why = 'memory'; break
    if why:
        kill_tree(proc.pid, known)
        try:
            proc.wait(timeout=10)
        except subprocess.TimeoutExpired:
            pass
        if why == 'time':
            sys.stderr.write('LIMIT: killed at the time limit (%s s)\n' % a_fmt(secs)); sys.exit(124)
        sys.stderr.write('LIMIT: killed at the memory limit (%s GB, %d MB)\n' % (a_fmt(gb), peak // 1024)); sys.exit(125)
    sys.stderr.write('LIMIT: peak %d MB, %d s\n' % (peak // 1024, int(time.time() - t0)))
    sys.exit(proc.returncode if proc.returncode >= 0 else 128 - proc.returncode)


def a_fmt(x):
    return str(int(x)) if x == int(x) else str(x)


main()
