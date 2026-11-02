-- Lethal Enforcers (Super Nintendo): force the first shot effect in a mission to kind T (effect list $0D00-$117F).
-- Run: MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py snes_effect_kinds.lua "roms/Lethal Enforcers (USA).sfc"
-- Put T (kind, e.g. 0x9) and MISSION (0 Training, 1-5) on the first line. Enters code 3, picks the mission with a simulated
-- gun shot, fires at random until the first effect spawns, swaps its kind at $84A9AA and shoots tT_mM_k (k = 3, 10, 20, 35).
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fire=nil
emu.addMemoryCallback(function()
  emu.write(0xB2,5,emu.memType.snesWorkRam)
  if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end
end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
local forced=nil local n=0
emu.addMemoryCallback(function()
  local st=emu.getState()
  print(string.format("SPAWN orig=%x parent=%x X=%x",st["cpu.a"],rd(0)+rd(1)*256,st["cpu.x"]))
  if forced==nil then forced=st["cpu.x"] st["cpu.a"]=T emu.setState(st) end
end, emu.callbackType.exec, 0x84A9AA, 0x84A9AA, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
math.randomseed(7)
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
press({up=true},60)
for _,b in ipairs({"b","b","b","a","b","b","b","a","right","left"}) do press({[b]=true},3) end
shoot(8,0x20)
local P={{0x30,0x60},{0x80,0x60},{0xD0,0x60},{0x30,0xB0},{0x80,0xB0},{0xD0,0xB0}}
shoot(P[MISSION+1][1],P[MISSION+1][2])
local k=0
for i=1,600 do
  at(function()
    if forced then
      k=k+1
      if k==3 or k==10 or k==20 or k==35 then
        local x=forced print(string.format("OBJ k=%d type=%x st=%x img=%x x=%x y=%x",k,w(x+0x14),w(x+0x1A),w(x),w(x+0xA),w(x+0xE)))
        shot(string.format("t%x_m%d_%d",T,MISSION,k)) end
      if k==40 then emu.stop(0) end
    else fire={math.random(16,240),math.random(40,200)} end
  end)
  wait(4)
end
