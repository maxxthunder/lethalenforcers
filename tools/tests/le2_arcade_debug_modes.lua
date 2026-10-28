-- Lethal Enforcers II (arcade, le2 = EAA): the three unreachable debug screens.
-- Sets the ROM debug flag ($2201FD; $2201F4 on le2u) so the joystick panel ($D5C000) is read, waits for attract,
-- then writes MODE (3 = character viewer, 4 = object editor, 5 = object viewer) to the mode byte $C00000.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py le2 tools/tests/le2_arcade_debug_modes.lua "roms;<folder with konamigx.zip>"
MODE=MODE or 4
mem=manager.machine.devices[":maincpu"].spaces["program"]
manager.machine.memory.regions[":maincpu"]:write_u8(0x2201fd,1)
wait(900)
run(function() for a=0xc00001,0xc00003 do mem:write_u8(a,0) end mem:write_u8(0xc00000,MODE) end)
wait(90) shot("mode"..MODE)
for _,b in ipairs({"P1 Down","P1 Down","P1 Button 1","P1 Right","P1 Button 2"}) do hold({b},6) wait(40) end
shot("mode"..MODE.."_after_input")
