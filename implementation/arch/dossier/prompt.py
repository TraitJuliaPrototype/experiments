#!/usr/bin/env python3
"""(sch/prompt.py with the begin of each step, CLOCK_MONOTONIC, as a fifth column) Types a session into a program's real prompt on a pseudo-terminal, one input at a time, and times each input.

    prompt.py [--log out.txt] [--tsv out.tsv] [--trace trace-file] [--timeout s] inputs.jl -- command [args...]

The inputs are separated by lines that start with `#--` (the rest of that line is the input's name). Each input is
pasted (bracketed paste), then Enter is pressed when its echo has ended; its time runs from Enter to the next
prompt. The first row, `start`, runs from the process's start to its first prompt. With --trace the file's lines
(`julia --trace-compile=file`) are counted between two prompts: what was compiled for the input."""
import sys, os, pty, re, select, time, argparse, struct, fcntl, termios, signal
i = sys.argv.index("--")
ap = argparse.ArgumentParser()
for a in ("log", "tsv", "trace"): ap.add_argument("--" + a)
ap.add_argument("--timeout", type=float, default=600)
ap.add_argument("--prompt", default="julia> "); ap.add_argument("--cols", type=int, default=140)
ap.add_argument("--typed", action="store_true", help="no bracketed paste; a second Enter after a `def`")
ap.add_argument("inputs"); o = ap.parse_args(sys.argv[1:i]); cmd = sys.argv[i + 1:]
steps, name, buf = [], None, []
for l in open(o.inputs):
    if l.startswith("#--"):
        if any(x.strip() for x in buf): steps.append((name, "".join(buf).rstrip("\n")))
        name, buf = l[3:].strip(), []
    else: buf.append(l)
if any(x.strip() for x in buf): steps.append((name, "".join(buf).rstrip("\n")))
ansi = re.compile(rb"\x1b\[[0-9;?]*[a-zA-Z]|\x1b[=>]|\r")
t0 = time.perf_counter()
pid, fd = pty.fork()
if pid == 0:
    os.environ.update(TERM="xterm", LINES="50", COLUMNS=str(o.cols)); os.execvp(cmd[0], cmd)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 50, o.cols, 0, 0))
raw, dead = bytearray(), False
live = open(o.log + ".raw", "wb", buffering=0) if o.log else None
def read(wait):
    global dead
    r, _, _ = select.select([fd], [], [], wait)
    if not r: return b""
    try: d = os.read(fd, 65536)
    except OSError: d = b""
    if not d: dead = True
    raw.extend(d)
    if live: live.write(d)
    return d
def until_prompt(limit):
    "reads to a prompt with nothing after it; the time of the read that brought it"
    start = len(raw); end = time.perf_counter() + limit
    while time.perf_counter() < end and not dead:
        d = read(1.0)
        t = time.perf_counter()
        at_prompt = lambda: ansi.sub(b"", bytes(raw[start:])).endswith(o.prompt.encode())
        if d and at_prompt():
            while read(0.05): pass
            if at_prompt(): return t, start
    return None, start
def ntrace():
    if not o.trace or not os.path.exists(o.trace): return 0
    return sum(1 for l in open(o.trace, errors="replace") if "precompile(" in l)
rows = []
t, _ = until_prompt(o.timeout); rows.append(("start", (t or time.perf_counter()) - t0, ntrace(), "ok" if t else "NO PROMPT", t0))
for name, text in steps:
    if dead: break
    n0 = ntrace()
    # a mode key (`?`, `]`, `;`) is typed, not pasted
    if text[0] in "?;]": os.write(fd, text[0].encode()); read(0.3); text = text[1:]
    os.write(fd, text.encode() if o.typed else b"\x1b[200~" + text.encode() + b"\x1b[201~")
    while read(0.15): pass
    a = time.perf_counter(); os.write(fd, b"\r\r" if o.typed and text.startswith("def ") else b"\r")
    t, s = until_prompt(o.timeout)
    out = ansi.sub(b"", bytes(raw[s:])).decode(errors="replace")
    st = "NO PROMPT" if t is None else ("ERROR" if re.search(r"^ERROR", out, re.M) else ("warning" if re.search(r"^[┌\[] ?(Warning|Info)", out, re.M) else "ok"))
    rows.append((name, (t or time.perf_counter()) - a, ntrace() - n0, st, a))
    if t is None: break
t1 = time.perf_counter()
if not dead:
    os.write(fd, b"\x04")
    e = time.perf_counter() + 60
    while not dead and time.perf_counter() < e: read(1.0)
    if not dead: os.kill(pid, signal.SIGKILL)
_, status, ru = os.wait4(pid, 0)
print(f'user {ru.ru_utime:.2f} s, system {ru.ru_stime:.2f} s, major faults {ru.ru_majflt}, minor {ru.ru_minflt}', file=sys.stderr)
rows.append(("exit", time.perf_counter() - t1, 0, f"code {os.waitstatus_to_exitcode(status)}", t1))
if o.log: os.remove(o.log + ".raw"); open(o.log, "wb").write(re.sub(rb"\x1b\[[0-9;?]*[a-zA-Z]|\x1b[=>]|\x07", b"", bytes(raw)).replace(b"\r\n", b"\n").replace(b"\r", b""))
tsv = "".join(f"{n}\t{t:.3f}\t{c}\t{s}\t{b:.6f}\n" for n, t, c, s, b in rows)
if o.tsv: open(o.tsv, "w").write("input\tseconds\tcompiled\tstatus\tbegin\n" + tsv)
print(tsv, end="")
