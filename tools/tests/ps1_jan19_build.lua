-- The 19 January 1997 build from the DUMMY.DA source archive, booted from a rebuilt disc.
-- Build: python tools/cpe2exe.py LE.CPE le0119.exe, then tools/mkpsx.py (see docs/playstation.md).
-- Run: python D:/repos/nbajam/tools/emu/bizhawk.py ps1_jan19_build.lua le0119.cue
-- Picks LE1 (d-pad left, R1), starts the bank stage, presses R2 for the debug overlay, then fires with R1.
DOMAIN="MainRAM"
client.SetSoundOn(false)
function hold(b,n) for i=1,n do joypad.set(b) emu.frameadvance() end end
hold({},3000)
hold({["P1 D-Pad Left"]=true},40) shot("a_aim") hold({["P1 R1"]=true},4) hold({},300) shot("a_pick")
for k=1,8 do hold({["P1 Start"]=true},4) hold({},200) hold({["P1 R1"]=true},4) hold({},200) shot("b"..k) end
hold({["P1 R2"]=true},4) hold({},30)
for k=1,12 do hold({["P1 R1"]=true},4) hold({},150) shot("c"..k) end
