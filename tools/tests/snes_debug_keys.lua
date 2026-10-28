-- Lethal Enforcers (Super Nintendo): the uncalled debug-key handler ($829E52), made live.
-- Redirects gameplay's JSL $8295A2 (at $808606) to a stub at $80C8E0 (free ROM) that also calls $829E52, then
-- starts Mission 1 and presses ACTION (default: Select+X = NIGHT VISION). Runs in Mesen 2:
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py tools/tests/snes_debug_keys.lua "roms/Lethal Enforcers (USA).sfc"
local _shot=shot; shot=function(n) at(function() _shot(n) end) end
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
-- patch: JSL $8295A2 at $808606 -> JSL $80C8E0 ; $80C8E0: JSL $8295A2 ; JSL $829E52 ; RTL
local function pw(o,bytes) for i,b in ipairs(bytes) do emu.write(o+i-1,b,emu.memType.snesPrgRom) end end
pw(0x606,{0x22,0xE0,0xC8,0x80})
pw(0x48E0,{0x22,0xA2,0x95,0x82, 0x22,0x52,0x9E,0x82, 0x6B})
P2={}
emu.addEventCallback(function() emu.setInput(P2,1) end, emu.eventType.inputPolled)
local fire=nil
emu.addMemoryCallback(function() if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
function st(t) at(function() print(string.format("%s mode %d A0 %d A2 %d 1EF6 %d 1B10 %d 1D5A %d 1CC0 %d C2 %04x 1D3C %d", t, w(0x42), w(0xA0), w(0xA2), w(0x1EF6), w(0x1B10), w(0x1D5A), w(0x1CC0), w(0xC2), w(0x1D3C))) end) end
function p2(b,n) at(function() P2=b end) wait(n or 4) at(function() P2={} end) wait(8) end
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
shoot(MX or 0x80, MY or 0x60)
wait(900) press({start=true},4) wait(60)
st("ingame") shot("a_before")
press(ACTION or {select=true,x=true},4) wait(40) st("after") shot("after1") wait(120) shot("after2")
