"""68EC020 linear disassembly: dis020.py image start end (file offsets; addresses shown +0x200000)"""
import sys,capstone as c
d=open(sys.argv[1],'rb').read(); a=int(sys.argv[2],16); b=int(sys.argv[3],16)
md=c.Cs(c.CS_ARCH_M68K,c.CS_MODE_BIG_ENDIAN|c.CS_MODE_M68K_020)
while a<b:
    got=False
    for i in md.disasm(d[a:min(b,a+64)],0x200000+a):
        print('%06x  %-8s %s'%(i.address,i.mnemonic,i.op_str)); a=i.address-0x200000+i.size; got=True; break
    if not got: print('%06x  dc.w %s'%(0x200000+a,d[a:a+2].hex())); a+=2
