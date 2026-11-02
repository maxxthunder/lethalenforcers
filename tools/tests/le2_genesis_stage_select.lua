-- Lethal Enforcers II (Genesis, USA/Europe): the new stage and section select Game Genie codes as ROM patches.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_genesis_stage_select.lua "roms/Lethal Enforcers II - Gun Fighters (USA).md"
-- Put STAGE (1-5) and SECT (0-7) on the first line. Patches at power-on, as a Game Genie would: $386 beq -> bra skips the
-- ROM checksum (red screen otherwise), $3CB0 is the starting stage, and $3CB6/$3CBA/$3CBC turn "clr.w $B18C; move.w #0,$B15E"
-- into "clr.w $B15E; move.w #SECT,$B18C". Logs the stage ($B18A) and section ($B18C) the game starts on.
client.SetSoundOn(false)
memory.write_u16_be(0x386,0x6014,"MD CART") memory.write_u16_be(0x3CB0,STAGE,"MD CART") memory.write_u16_be(0x3CB6,0xB15E,"MD CART") memory.write_u16_be(0x3CBA,SECT,"MD CART") memory.write_u16_be(0x3CBC,0xB18C,"MD CART")
wait(300)
for i=1,6 do press({Start=true},2) wait(60) end
wait(300) shot(string.format("st%d_sec%d",STAGE,SECT)) log(string.format("stage %d section %d", r16(0xB18A), r16(0xB18C)))
