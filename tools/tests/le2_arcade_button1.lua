-- Lethal Enforcers II (arcade, le2 = EAA): the debug panel's bit 4 (Button 1), which MAME leaves unwired.
-- Sets the ROM debug flag ($2201FD), then forces bit 4 low (pressed; the panel is active low) in reads of $D5C000
-- with a read tap. In attract it should toggle $C00B46 and freeze the game (main loop $201B08); in the object
-- viewer (mode 5) it should step KIND ($C03DEC) up.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py le2 tools/tests/le2_arcade_button1.lua "roms;<folder with konamigx.zip>"
local sp=manager.machine.devices[":maincpu"].spaces["program"]
manager.machine.memory.regions[":maincpu"]:write_u8(0x2201fd,1)
local force,seen=0,false
_b1=sp:install_read_tap(0xd5c000,0xd5c003,"button1",function(off,data,mask)
  if mask&0xff000000~=0 then
    if not seen then seen=true log(string.format("panel read: off %x data %08x mask %08x",off,data,mask)) end
    if force>0 then data=data&~0x10000000 end
  end
  return data end)
everyframe=function() if force>0 then force=force-1 end end
local function press() run(function() force=2 end) wait(6) end
local function st(tag) run(function() local b={} for i=0,7 do b[#b+1]=string.format("%02x",sp:read_u8(0xc00b46+i)) end
  log(string.format("%s: $C00B46.. %s  KIND %02x  mode %02x",tag,table.concat(b," "),sp:read_u8(0xc03dec),sp:read_u8(0xc00000))) end) end
-- control: attract moves on its own over 60 frames; then the same span after one press, and after a second press
wait(1500) st("attract") shot("b1_a") wait(60) shot("b1_a2")
press() st("pressed once") shot("b1_b") wait(60) shot("b1_b2") wait(240) st("four seconds later") shot("b1_c")
press() st("pressed again") wait(60) shot("b1_d")
-- object viewer: KIND up
run(function() for a=0xc00001,0xc00003 do sp:write_u8(a,0) end sp:write_u8(0xc00000,5) end)
wait(120) st("viewer") shot("b1_v0")
for i=1,3 do press() wait(20) st("viewer, Button 1 x"..i) end
shot("b1_v3")
