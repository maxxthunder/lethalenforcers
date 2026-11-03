-- Lethal Enforcers (Super Nintendo): the known USA Game Genie codes ported to the Europe and Japan ROMs, as ROM patches.
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py tools/tests/snes_codes_regions.lua "roms/Lethal Enforcers (Japan).sfc"
-- First line: REG='EU' or 'JP' (default 'US'), PATCH=true (none = control). Patches no damage (DEC of lives $B2 -> NOP)
-- and infinite bullets (DEC of $1FC0 -> NOP); Japan's code sits $0A later in bank $82. Starts mission 1 from the
-- Stage Select screen with a simulated gun shot, lets the enemies shoot for a minute, then fires and logs lives and ammo.
REG=REG or 'US'
local d=REG=='JP' and 0x0A or 0
local function rom(a) return ((a&0x7F0000)>>1)|(a&0x7FFF) end
if PATCH then
  emu.write(rom(0x829979+d),0xEA,emu.memType.snesPrgRom)
  emu.write(rom(0x82A6FB+d),0xEA,emu.memType.snesPrgRom)
end
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fire=nil
emu.addMemoryCallback(function() if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end end, emu.callbackType.exec, 0x82BB3F+(REG=='JP' and 0x0A or 0), 0x82BB3F+(REG=='JP' and 0x0A or 0), emu.cpuType.snes, emu.memType.snesMemory)
for i=1,40 do wait(30) press({start=true},2) end
wait(660) at(function() fire={0x80,0x60} end) wait(400)
for k=1,4 do at(function() fire={0x60+k*16,0x70} end) wait(20) at(function() print(string.format("shot%d ammo %d",k,w(0x1FC0))) end) end
for k=1,12 do wait(300) at(function() print(string.format("t%02d lives %d ammo %d credits %d",k,w(0xB2),w(0x1FC0),w(0x1FF6))) end) end
at(function() shot(REG..(PATCH and "_on" or "_off")) end)
