"""6309 linear disassembly: dis6309.py rom fileoff_start fileoff_end cpu_base"""
import sys,capstone as c
d=open(sys.argv[1],'rb').read(); a=int(sys.argv[2],16); b=int(sys.argv[3],16); base=int(sys.argv[4],16)
md=c.Cs(c.CS_ARCH_M680X,c.CS_MODE_M680X_6309)
while a<b:
    got=False
    for i in md.disasm(d[a:a+8],base+((a&0x1fff)+base if base<0x8000 else a-0x38000)):
        print('%05x %04x  %-6s %s'%(a,i.address,i.mnemonic,i.op_str)); a+=i.size; got=True; break
    if not got: print('%05x       db %02x'%(a,d[a])); a+=1
