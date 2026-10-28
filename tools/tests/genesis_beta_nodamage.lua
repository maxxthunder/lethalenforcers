-- Lethal Enforcers (Genesis) 1993-08-13 beta: C on the title menu toggles NO DAMAGE ($A156), then a 1P joypad game.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/genesis_beta_nodamage.lua "roms/Lethal Enforcers (USA) (Beta) (1993-08-13).md"
-- Comment out the C press for the control run: the player dies and the game returns to the title.
genesis.setlayer_bga(true) genesis.setlayer_bgb(true) genesis.setlayer_bgw(true)
local f=0
while r16(0xa042)~=5 and f<3000 do if f%90==0 then press({Start=true},2) else wait(1) end f=f+1 end
wait(120) log("menu state "..r16(0xa042).." a156="..r16(0xa156))
press({C=true},2) wait(20) shot("nodamage_menu") log("after C a156="..r16(0xa156))
press({Down=true},2) wait(10) press({Start=true},2)
for i=1,90 do wait(60) end
log("after 90 s: life $A09F="..r8(0xa09f).." state "..r16(0xa042))
shot("nodamage_play")
