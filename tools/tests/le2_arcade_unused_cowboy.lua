-- Lethal Enforcers II (arcade, le2 = EAA): draw the unused cowboy frame ($25F306) in game, in its real colours.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py le2 tools/tests/le2_arcade_unused_cowboy.lua "roms;<folder with konamigx.zip>"
-- Kind 13 (TET) action 5 starts on frame $25F36A; the unused $25F306 sits just before it. Points kind 13's action 0
-- at action 5's animation ($25F96E) so a freshly spawned TET starts on it, and with PATCH points that step at $25F306.
-- Spawns kind 13 with the object editor (debug flag $2201FD, mode 4; each P1 Right spawns the next kind).
PATCH = PATCH ~= false
mem=manager.machine.devices[":maincpu"].spaces["program"]
local reg=manager.machine.memory.regions[":maincpu"]
reg:write_u8(0x2201fd,1)
reg:write_u32(0x25FA8E,0x0025F96E)
if PATCH then reg:write_u32(0x25F96E,0x0025F306) end
wait(900)
run(function() for a=0xc00001,0xc00003 do mem:write_u8(a,0) end mem:write_u8(0xc00000,4) end)
wait(120)
for i=1,13 do hold({"P1 Right"},4) wait(40) end
shot(PATCH and "unused" or "used")
