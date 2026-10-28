-- Lethal Enforcers (Super Nintendo): stage-select code Up (hold), B B B A B B B A Right Left sets $1CA6;
-- then a shot in the top strip at X 0-63 picks the section ($A2/$1F08 = X/16) for the mission shot next.
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py tools/tests/snes_section_select.lua "roms/Lethal Enforcers (USA).sfc"
-- SECT=-1 is the control run (no code). Gun shots are simulated by writing the gun-1 object ($0490) before $82BB3F reads it.
SECT=SECT or 3
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fire=nil
emu.addMemoryCallback(function()
  if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end
end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
if SECT>=0 then
  press({up=true},60)  -- held: moves the pad crosshair above the panels so the B presses don't pick a stage
  for _,b in ipairs({"b","b","b","a","b","b","b","a","right","left"}) do press({[b]=true},3) end
  at(function() print("code $1CA6="..w(0x1CA6)) end)
  shoot(SECT*16+8,0x20)
end
shoot(0x80,0x60)  -- MISSION 1
for k=1,40 do wait(60) end
at(function() print("mission $A0="..w(0xA0).." section $A2="..w(0xA2)) shot("section"..SECT) end)
