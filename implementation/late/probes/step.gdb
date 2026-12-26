set pagination off
set confirm off
set breakpoint pending on
handle SIGSEGV nostop noprint pass
break getppid
handle SIGUSR2 nostop noprint pass
run
python
import gdb,collections
gdb.execute("break "+gdb.parse_and_eval("$ENTRY").string())
for _ in range(20): gdb.execute("continue",to_string=True)
start=gdb.selected_frame().pc()
seq=[]
while True:
    pc=gdb.selected_frame().pc()
    if seq and pc==start: break
    s=gdb.execute("x/i $pc",to_string=True).strip()
    seq.append(s)
    gdb.execute("stepi",to_string=True)
    if len(seq)>900: break
c=collections.OrderedDict()
import re
for s in seq:
    m=re.search(r"<([^+>]+)",s); f=m.group(1) if m else "jit"
    c[f]=c.get(f,0)+1
print("TOTAL",len(seq)); print(dict(c)); open(gdb.parse_and_eval("$OUT").string(),"w").write("\n".join(seq))
end
kill
quit
