-- Lethal Enforcers (Genesis, USA): show groups A, B, D, E and F's unused frames in game (group G has its own test,
-- genesis_unused_suit.lua). First line: GROUP ("A", "B", "D", "E" or "F"); NOPATCH=true for the control run.
-- Master code, start on stage 1 section 1, no damage. Assist: the four records that spawn type $58 there (wave 0,
-- records 2, 8, 14 and 22; type words from $7736A) get the group's own object type, so its colours are right; group E
-- is $58 already.
-- Then the type's spawn script (+4 of its $FCEE record) has its frame entries ([long gfx][word duration][long mapping])
-- pointed at the unused blocks, each held DUR frames. Logs every unpack of the unused blocks at the decompressor
-- ($1DD0, block in A5) and shoots every 8 frames from SHOT for 400 frames.
-- run.sh uA genesis_unused_frames.lua "Lethal Enforcers (USA).md" 'GROUP="A"'
client.SetSoundOn(false)
local G={
  A={type=0x2E,ent={0x7B08E,0x7B0A2,0x7B0AC},blk={0x10A690,0x10A878}},
  B={type=0x9B,ent={0x7B9CA,0x7B9D4,0x7B9DE,0x7B9E8},blk={0x113CAE,0x113E4C,0x113FF2,0x1142EC}},
  D={type=0x25,ent={0x7CA98,0x7CAB6},blk={0x138E08}},
  E={type=0x58,ent={0x7F0D8,0x7F0E2,0x7F0EC},blk={0x148232,0x148518,0x1487C0}},
  F={type=0x2D,ent={0x7CEE8,0x7CF06},blk={0x1589D4,0x159514}},
}
local g=G[GROUP]
local function w(a,v) memory.write_u16_be(a,v,"MD CART") end
w(0x384,0x6014) w(0x2C28,1) w(0x2C2C,0x5078+0x200) w(0x43D0,0x7000)
for _,r in ipairs({2,8,14,22}) do w(0x77356+2+16*(r-1)+2,g.type) end
if not NOPATCH then for i,a in ipairs(g.ent) do local b=g.blk[(i-1)%#g.blk+1] w(a,b>>16) w(a+2,b&0xFFFF) w(a+4,DUR or 0x30) end end
local f=0
local seen={}
event.onmemoryexecute(function() local a=emu.getregister("M68K A5")
  for _,b in ipairs(g.blk) do if a==b then log(string.format("f%d unused block %x",f,a)) end end end,0x1DD0)
while r16(0xa042)~=5 and f<3000 do if f%90==0 then press({Start=true},2) else wait(1) end f=f+1 end
wait(120) press({Down=true},2) wait(10) press({Start=true},2)
local d={"Up","Down","Left","Right"} math.randomseed(40)
SHOT=SHOT or 1150
for k=1,SHOT+400 do joypad.set({["P1 "..d[math.random(4)]]=true,["P1 B"]=(k%2==0)}) emu.frameadvance() f=f+1
  for i=0,39 do local t=r16(0xE700+i*0x50) if t==g.type and not seen[i] then seen[i]=true log(string.format("f%d type %02X in slot %d",f,t,i)) end end
  if f>=SHOT and f<SHOT+400 and f%8==0 then shot(string.format("%s%s%04d",GROUP,NOPATCH and "c" or "p",f)) end end
