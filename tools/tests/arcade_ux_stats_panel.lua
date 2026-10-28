-- Lethal Enforcers (arcade, lethalenux): show the uncalled stats panel (bank 27 entry $06 = $1353).
-- Points entry $02 (GAME AUDITS) at $1353 and NOPs the panel's own clear-screen call (JSR [$801A] at $1353),
-- which otherwise wipes it every other frame. Then Test -> GAME AUDITS -> trigger.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py lethalenux tools/tests/arcade_ux_stats_panel.lua roms
-- lethalenua: entry $06 = $1784, NOP at $37784, and apply the patch after the power-on ROM check. MAME draws the game upside down.
local rom=manager.machine.memory.regions[":maincpu"]
rom:write_u8(0x36002,0x13) rom:write_u8(0x36003,0x53)
for i=0,3 do rom:write_u8(0x37353+i,0x12) end
wait(600) hold({"Service Mode"},10) wait(240)
for i=1,8 do hold({"2 Players Start"},4) wait(20) end
hold({"P1 Button 1"},2)
wait(30) shot("stats_panel")
