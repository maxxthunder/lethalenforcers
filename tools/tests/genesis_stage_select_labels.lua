-- Lethal Enforcers (Genesis, USA): retail stage select with the beta's STAGE and SECTION labels and values put back (ROM patch).
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/genesis_stage_select_labels.lua "roms/Lethal Enforcers (USA).md"
-- LBL is the beta's option-label table and strings ($308C-$30F9 in the 1993-08-13 beta), copied to free ROM at $1FF000; the lea
-- at $2EB6 points there. HOOK replaces "bsr $3028; rts" at $2F94 with a jump to code that redraws and then draws $A170 and
-- $A172+1 with the number routine ($3DFA), as the beta's $3032/$3040 do. Plus the master code and the two known stage select
-- codes. NOPATCH=true is the control run.
LBL={0x001E,0x002A,0x0034,0x0040,0x004C,0x0052,0x0058,0xFFFF,0xC114,0x3234,0x3C26,0x3230,0x002E,0x321C,0x1EFF,0xC388,0x1C26,0x2020,0x261A,0x3E2C,0x3C46,0xFF00,0xC508,0x2216,0x2E1E,0x002E,0x321C,0x1EFF,0xC688,0x3A32,0x3E30,0x1C00,0x2E32,0x1C1E,0xFF00,0xC808,0x3A32,0x3E30,0x1C00,0x1A24,0x1E1A,0x2AFF,0xC988,0x1E44,0x263C,0xFF00,0xCB08,0x3A3C,0x1622,0x1EFF,0xCC88,0x3A1E,0x1A3C,0x2632,0x30FF}
HOOK={0x4EB9,0x0000,0x3028,0x4DF9,0x0000,0xCB2A,0x3038,0xA170,0x4EB9,0x0000,0x3DFA,0x4DF9,0x0000,0xCCAA,0x3038,0xA172,0x5240,0x4EB9,0x0000,0x3DFA,0x4E75}
client.SetSoundOn(false)
local function w(a,v) memory.write_u16_be(a,v,"MD CART") end
if not NOPATCH then
  w(0x384,0x6014)                                   -- master code: skip the ROM checksum
  w(0x2F3C,0x7207) w(0x2F88,0x7007)                 -- known stage select codes (cursor reaches 7 rows)
  for i,v in ipairs(LBL) do w(0x1FF000+2*(i-1),v) end  -- the beta's option labels, STAGE and SECTION included
  w(0x2EB8,0x001F) w(0x2EBA,0xF000)                 -- lea $1FF000,a4
  for i,v in ipairs(HOOK) do w(0x1FF100+2*(i-1),v) end -- redraw, then the stage and section numbers
  w(0x2F94,0x4EF9) w(0x2F96,0x001F) w(0x2F98,0xF100) -- jmp $1FF100
end
for i=1,5 do wait(90) press({Start=true},2) end
wait(90)
for i=1,4 do press({Down=true},2) wait(20) end
press({Start=true},2) wait(90) shot("a_options")
for i=1,5 do press({Down=true},2) wait(20) end
press({Right=true},2) wait(10) press({Right=true},2) wait(20) shot("b_stage")
press({Down=true},2) wait(20) press({Right=true},2) wait(20) shot("c_section")
log(string.format("stage %d section %d",r16(0xA170),r16(0xA172)))
