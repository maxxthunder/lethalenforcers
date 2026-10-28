"""cpe2exe.py in.cpe out.exe: convert an SN Systems CPE to a PS-X EXE (load chunks + PC)."""
import sys, struct
d=open(sys.argv[1],'rb').read(); assert d[:4]==b'CPE\x01'; i=4; mem={}; pc=None; chunks=[]
while i<len(d):
    t=d[i]; i+=1
    if t==0: break
    if t==1:
        a,n=struct.unpack('<II',d[i:i+8]); i+=8; chunks.append((a,d[i:i+n])); i+=n
    elif t==3:
        r,v=struct.unpack('<HI',d[i:i+6]); i+=6
        if r==0x90: pc=v
    elif t==8: i+=1
    else: raise ValueError('chunk %d at %x'%(t,i-1))
lo=min(a for a,_ in chunks); hi=max(a+len(b) for a,b in chunks); size=(hi-lo+2047)//2048*2048
img=bytearray(size)
for a,b in chunks: img[a-lo:a-lo+len(b)]=b
h=bytearray(0x800); h[:8]=b'PS-X EXE'
struct.pack_into('<IIIIIIIIII',h,0x10,pc,0,lo,size,0,0,0,0,0x801FFFF0,0)
h[0x4c:0x4c+38]=b'Sony Computer Entertainment Inc. for North America area'[:38]
open(sys.argv[2],'wb').write(h+img)
print('pc %08x load %08x size %x chunks %d'%(pc,lo,size,len(chunks)))
