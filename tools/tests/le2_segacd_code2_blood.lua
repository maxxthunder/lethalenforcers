-- Lethal Enforcers II (Sega CD): code 2 (A C B B Up Up Up Left Left A B C C on the title) turns on blood.
-- Enters the code (CODE=false for the control run), starts a 1P JOYPAD game, then auto-aims: each frame it points
-- P1's crosshair ($98BA/$98BE) at a live target in the object list ($9A30-$A990, stride $60: kind +0, X +$A,
-- Y +$E, HP +$1E) and fires with A (C reloads). Logs every kind-$15B (blood splat) object that appears.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_segacd_code2_blood.lua "roms/Lethal Enforcers II - Gun Fighters (USA).chd"
CODE=CODE==nil and true or CODE
local function p16(a) return memory.read_u16_be(a,"CD PRG RAM") end
local function s16(a) local v=p16(a) if v>=0x8000 then v=v-0x10000 end return v end
local function w16(a,v) memory.write_u16_be(a,v&0xffff,"CD PRG RAM") end
local C2={"A","C","B","B","Up","Up","Up","Left","Left","A","B","C","C"}
wait(900)
for t=1,40 do
  w16(0x9460,0) for i=0,15 do memory.write_u8(0x9462+i,0,"CD PRG RAM") end
  if CODE then for _,b in ipairs(C2) do press({[b]=true},3) end else for i=1,13 do press({Left=true},3) end end
  wait(10)
  if p16(0x9460)==13 then break end wait(60)
end
log("$B918="..p16(0xb918))
press({Start=true},4) wait(150) press({Down=true},4) wait(20) press({Start=true},4) wait(1100)
local seen={}
for f=1,300 do
  local tgt=nil
  for a=0x9a30,0xa990-1,0x60 do
    local k=p16(a)
    if k==0x15b and not seen[a] then seen[a]=true log(string.format("frame %d: blood object at x %d y %d",f,s16(a+0xa),s16(a+0xe))) end
    if k~=0 and k~=0x15b and s16(a+0x1e)>0 and memory.read_u32_be(a+0x30,"CD PRG RAM")~=0 then
      local x,y=s16(a+0xa),s16(a+0xe)
      if x>8 and x<248 and y>20 and y<220 and not tgt then tgt={x,y-30} end
    end
  end
  if tgt then w16(0x98ba,tgt[1]) w16(0x98be,tgt[2]) end
  if f%8==0 and tgt then joypad.set({["P1 A"]=true}) end
  if f%56==4 then joypad.set({["P1 C"]=true}) end
  emu.frameadvance()
  if f==26 then shot(CODE and "with_code" or "without_code") end
end
