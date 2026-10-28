-- Lethal Enforcers II: The Western (Japan, Mega-CD): OPTION MODE's GAME MODE cycles ARCADE, STREET, PRACTICE.
-- Needs the Japanese Mega-CD BIOS (Start opens the CD player; A then Start boots the disc).
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_segacd_jp_street.lua "roms/Lethal Enforcers II - The Western (Japan).chd"
client.SetSoundOn(false)
wait(400) press({Start=true},4) wait(200) press({A=true},4) wait(300) press({Start=true},4)
wait(2500)
press({Start=true},3) wait(150) press({Start=true},3) wait(150) shot("a_menu")
for i=1,4 do press({Down=true},3) wait(20) end shot("b_opt")
press({Start=true},3) wait(150) shot("c_options")

for k=1,4 do press({Right=true},3) wait(30) shot("e"..k) end
