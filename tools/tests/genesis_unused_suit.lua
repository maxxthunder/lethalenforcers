-- Lethal Enforcers (Genesis, USA): show group G's four unused frames (the man in a suit) in stage 4, section 0.
-- Master code, start on stage 4, no damage; then the man's script $80CB0 has its play-back half (4 entries from
-- $80CEC: [long gfx][word duration][long mapping]) pointed at the unused blocks, each held DUR frames. Logs every
-- unpack of his blocks at the decompressor ($1DD0, block in A5) and shoots frames 1490-1900. NOPATCH=true for the
-- control run. Changing the mapping long (MAPS) made no difference on screen.
-- run.sh suit genesis_unused_suit.lua "Lethal Enforcers (USA).md" ""
client.SetSoundOn(false)
local function w(a,v) memory.write_u16_be(a,v,"MD CART") end
w(0x384,0x6014) w(0x2C28,4) w(0x43D0,0x7000)
local U={0x16B858,0x16BA76,0x16BC7E,0x16BE9A}
local M=MAPS or {0x1FDB9C,0x1FDBAE,0x1FDBBC,0x1FDBCE}
for i,b in ipairs(U) do if not NOPATCH then local a=0x80CEC+(i-1)*10 w(a,b>>16) w(a+2,b&0xFFFF) w(a+4,DUR or 0x30) w(a+6,M[i]>>16) w(a+8,M[i]&0xFFFF) end end
local f=0
event.onmemoryexecute(function() local a=emu.getregister("M68K A5")
  for _,b in ipairs(U) do if a==b then log(string.format("f%d block %x",f,a)) end end
  if a==0x16B66E then log(string.format("f%d used %x",f,a)) end end,0x1DD0)
while r16(0xa042)~=5 and f<3000 do if f%90==0 then press({Start=true},2) else wait(1) end f=f+1 end
wait(120) press({Down=true},2) wait(10) press({Start=true},2)
local d={"Up","Down","Left","Right"} math.randomseed(40)
for k=1,1900 do joypad.set({["P1 "..d[math.random(4)]]=true,["P1 B"]=(k%2==0 and f<1300)}) emu.frameadvance() f=f+1
  if f>=1490 and f<=1900 and f%4==0 then shot(string.format("%s%04d",NOPATCH and "c" or "p",f)) end end
