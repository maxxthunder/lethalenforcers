-- Lethal Enforcers (Super Nintendo): code coverage for one stage-select panel and starting section.
-- Run: MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py snes_coverage_missions.lua "roms/Lethal Enforcers (USA).sfc"
-- Put MISSION (0 Training, 1-5), SECT (0-3), SEED and FRAMES (5000) on the first line; give each run its own folder,
-- since mesen.py writes its _s.lua next to the script. Enters code 3, picks the section and mission with simulated gun
-- shots (the gun-1 object written before $82BB3F reads it), holds lives ($B2) at 5 and sets the section-skip flag
-- $1B10 about every 1,500 frames. Prints COV lines (address:P register) like snes_coverage.lua.
local seen={}
emu.addMemoryCallback(function(addr)
  if seen[addr]==nil then local st=emu.getState() seen[addr]=st["cpu.ps"] or -1 end
end, emu.callbackType.exec, 0x000000, 0xFFFFFF, emu.cpuType.snes, emu.memType.snesMemory)
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fire=nil
emu.addMemoryCallback(function()
  emu.write(0xB2,5,emu.memType.snesWorkRam)
  if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end
end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
math.randomseed(SEED)
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
press({up=true},60)
for _,b in ipairs({"b","b","b","a","b","b","b","a","right","left"}) do press({[b]=true},3) end
shoot(SECT*16+8,0x20)
local P={{0x30,0x60},{0x80,0x60},{0xD0,0x60},{0x30,0xB0},{0x80,0xB0},{0xD0,0xB0}}
shoot(P[MISSION+1][1],P[MISSION+1][2])
local B={"a","b","x","y","l","r","up","down","left","right","start","select"}
for i=1,FRAMES//12 do
  if i%120==0 then at(function() emu.write(0x1B10,1,emu.memType.snesWorkRam) end) end
  if math.random()<0.5 then at(function() fire={math.random(0,255),math.random(0,223)} end) end
  local s={}
  for k=1,math.random(0,2) do local b=B[math.random(1,#B)] if (b~="select" and b~="start") or math.random()<0.1 then s[b]=true end end
  for j=1,math.random(2,10) do q[#q+1]=s end
  wait(math.random(1,8))
end
at(function() shot(string.format("m%d_s%d_end",MISSION,SECT)) end)
at(function()
  local t={} for a,ps in pairs(seen) do t[#t+1]=string.format("%06x:%d",a,ps) end
  for i=1,#t,1500 do print("COV "..table.concat(t," ",i,math.min(i+1499,#t))) end
end)
