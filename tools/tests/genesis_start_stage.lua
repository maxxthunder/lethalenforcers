-- Lethal Enforcers (Genesis): the new "start on stage N, section S" Game Genie codes as ROM patches.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/genesis_start_stage.lua "roms/Lethal Enforcers (USA).md"
-- Put STAGE (1-5), SECT (0-4) and, for the Europe ROM, EU=true on the first line. Title Start runs "move.w #1,$A170;
-- clr.w $A172" ($2C26, Europe $2C5A): the stage immediate becomes STAGE and the clr becomes addq.w #SECT (game over and
-- power-on leave the section at 0). Logs the stage and section the game starts on.
client.SetSoundOn(false)
local d=EU and 0x34 or 0
memory.write_u16_be(0x384,0x6014,"MD CART") memory.write_u16_be(0x2C28+d,STAGE,"MD CART")
if SECT>0 then memory.write_u16_be(0x2C2C+d,0x5078+SECT*0x200,"MD CART") end
local f=0
while r16(0xa042)~=5 and f<3000 do if f%90==0 then press({Start=true},2) else wait(1) end f=f+1 end
wait(120) press({Down=true},2) wait(10) press({Start=true},2) wait(300)
log(string.format("stage %d section %d",r16(0xA170),r16(0xA172))) shot("s"..STAGE.."_"..SECT)
