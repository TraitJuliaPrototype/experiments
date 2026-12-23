using TraitWorld; const TW=TraitWorld
for n in TW.TraitBase.DECLARED
    f=getglobal(Base,n); es=TW._entries(f)
    println("D\t",n,"\t",length(es),"\t",join([string(Base.unwrap_unionall(e[1]).parameters[2:end]...)*" -> "*string(e[2]) for e in es]," ; ")[1:min(end,400)])
end
