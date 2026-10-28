-- Lethal Enforcers (Super Nintendo): pause codes, checked on unpause against the buffer at $7E4490.
-- CODE='c1' (Up x3, Down x3, L R L R L R, B A B A B A B A): $1FF6 (credits) = 8.
-- CODE='c2' (A Y A Y, L R L R shoulders, X, B B B B): toggles $1B26 (1 = shooting a civilian costs a life).
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py tools/tests/snes_pause_codes.lua "roms/Lethal Enforcers (USA).sfc"
CODE=CODE or 'c2'
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fire=nil
emu.addMemoryCallback(function() if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
for i=1,40 do wait(30) press({start=true},2) end
wait(600) at(function() fire={0x80,0x60} end) wait(1500)
press({start=true},3) wait(120) press({start=true},3) wait(120)   -- the first Start doesn't pause
at(function() print("paused $DA="..w(0xDA).." $1B26="..w(0x1B26).." $1FF6="..w(0x1FF6)) ww(0x1FF6,3) end)
local seq = CODE=="c2" and {"a","y","a","y","l","r","l","r","x","b","b","b","b"}
  or {"up","up","up","down","down","down","left","right","left","right","left","right","b","a","b","a","b","a","b","a"}
for _,b in ipairs(seq) do press({[b]=true},3) end
press({start=true},3) wait(30)
at(function() print("unpaused $1B26="..w(0x1B26).." $1FF6="..w(0x1FF6)) end)
