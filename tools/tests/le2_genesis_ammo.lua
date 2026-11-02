-- Lethal Enforcers II (Genesis, USA/Europe): the new infinite ammo code ($CF0: subq.w #1,(a2) -> tst.w (a2)) in MAME, which has
-- two 3-button pads (so the menu offers 1PLAYER JOYPAD1). Put AM=true on the first line; without it, the control run.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py genesis tools/tests/le2_genesis_ammo.lua "roms;<bios folder>" -cart "roms/Lethal Enforcers II - Gun Fighters (USA).md"
-- Moves the cursor into the play area (shots need Y between $20 and $C0), fires with A and logs ammo ($B0BE) and lives.
local r=manager.machine.memory.regions[":mdslot:cart:rom"]
r:write_u16(0x386,0x6014) if AM then r:write_u16(0xCF0,0x4A52) end
local mem=manager.machine.devices[":maincpu"].spaces["program"]
wait(300) for i=1,4 do hold({"P1 Start"},3) wait(60) end wait(300)
for k=1,12 do
  if k==1 then hold({"P1 Down"},40) hold({"P1 Right"},30) end for j=1,4 do hold({"P1 A"},3) wait(12) end
  run(function() log(string.format("t%02d ammo %d lives %x weapon %d", k, mem:read_u16(0xffb0be), mem:read_u16(0xffb0ae), mem:read_u16(0xffb0ba))) end)
end
