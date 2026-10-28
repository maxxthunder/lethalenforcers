-- Lethal Enforcers (Genesis, USA): the stage select Game Genie codes as ROM patches ($2F3C/$2F88: moveq #5 -> #7).
-- Patches once the title menu is up (patching at power-on blanks the screen), opens Options and moves onto the two
-- blank rows below EXIT. NOPATCH=true is the control run.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/genesis_stage_select.lua "roms/Lethal Enforcers (USA).md"
genesis.setlayer_bga(true) genesis.setlayer_bgb(true) genesis.setlayer_bgw(true)
client.SetSoundOn(false)
for i=1,5 do wait(90) press({Start=true},2) end
wait(90) shot("a_menu")
if not NOPATCH then memory.write_u8(0x2F3D,7,"MD CART") memory.write_u8(0x2F89,7,"MD CART") end
for i=1,4 do press({Down=true},2) wait(20) end shot("b_on_options")
press({Start=true},2) wait(90) shot("c_options")
for i=1,5 do press({Down=true},2) wait(20) end
for k=1,8 do wait(4) shot(string.format("row6_%d",k)) end
press({Down=true},2) wait(20)
press({Right=true},2) wait(10) press({Right=true},2) wait(10)
for k=1,8 do wait(4) shot(string.format("row7_%d",k)) end
