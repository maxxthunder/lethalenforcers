-- Lethal Enforcers II (arcade, le2 = EAA): every object kind in the object viewer (debug mode 5/6), one shot each.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py le2 tools/tests/le2_arcade_object_kinds.lua "roms;<folder with konamigx.zip>"
-- Sets the debug flag ($2201FD), writes mode 5, then steps KIND ($C03DEC) down with P1 Button 2 (Button 1 steps it
-- up but is not wired in MAME), so the shots run k00, k42, k41, ... k01. The 3-letter kind names are at $22E24B.
mem=manager.machine.devices[":maincpu"].spaces["program"]
manager.machine.memory.regions[":maincpu"]:write_u8(0x2201fd,1)
wait(900)
run(function() for a=0xc00001,0xc00003 do mem:write_u8(a,0) end mem:write_u8(0xc00000,5) end)
wait(120)
for i=0,66 do
  local k=(67-i)%67
  run(function() log(string.format("KIND %02x acts=%d",mem:read_u8(0xc03dec),mem:read_u8(0xc03df0))) end)
  wait(60) shot(string.format("k%02x",k))
  hold({"P1 Button 2"},2) wait(20)
end
