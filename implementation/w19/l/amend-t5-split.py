import subprocess
msg = subprocess.run(['git','log','-1','--format=%B'],capture_output=True,text=True,check=True).stdout
if msg.startswith("gf, datatype: a membership invalidates as a method does"):
    old = "- A pattern bounded by a set (`P{Z} where Z <: X`)"
    new = ("- The ambiguity report at a declaration asks the lookup in the entry's world, before the counter\n"
           "  advances to it (`ml_matches_i`: the lookup at any world; `ml_matches` keeps the guard for a world past\n"
           "  the counter, as before).\n"
           "- A pattern bounded by a set (`P{Z} where Z <: X`)")
    assert msg.count(old) == 1
    subprocess.run(['git','commit','-q','--amend','-m',msg.replace(old,new).rstrip('\n')+'\n'],check=True)
    print('amended T5')
