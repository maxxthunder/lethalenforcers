import sys,re
# Lethal Enforcers (Genesis) text: 0x00 space, digits 0x02.., A=0x16 step 2, 0xFF end; strings prefixed by a VRAM word
T={0:' '}
for i in range(10): T[2+2*i]=str(i)
for i in range(26): T[0x16+2*i]=chr(65+i)
d=open(sys.argv[1],'rb').read(); mn=int(sys.argv[2]) if len(sys.argv)>2 else 4
i=0
while i<len(d):
    j=i
    while j<len(d) and d[j] in T: j+=1
    if j<len(d) and d[j]==0xff and j-i>=mn:
        s=''.join(T[b] for b in d[i:j])
        if sum(c.isalpha() for c in s)>=3 and re.search('[AEIOUY]',s):
            pre=d[i-2:i].hex() if i>=2 else ''
            print('%06x %s %s'%(i,pre,s))
        i=j+1
    else: i=max(j,i+1)
