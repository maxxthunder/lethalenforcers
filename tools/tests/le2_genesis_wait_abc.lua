-- Lethal Enforcers II (Genesis, USA): script command $FFFF reaches the orphaned handler at $2012, "wait until pad 1 holds A+B+C".
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_genesis_wait_abc.lua "roms/Lethal Enforcers II - Gun Fighters (USA).md"
-- Puts $FFFF over stage 1-1's sound command at $A666 (Europe: EU=true, $A66E) (plus the checksum skip), logs the script position ($B152) for 20 s,
-- then holds A+B+C. NOPATCH=true is the control run.
client.SetSoundOn(false)
memory.write_u16_be(0x386,0x6014,"MD CART")
if not NOPATCH then memory.write_u16_be(EU and 0xA66E or 0xA666,0xFFFF,"MD CART") end
wait(300)
for i=1,6 do press({Start=true},2) wait(60) end
for k=1,20 do wait(60) log(string.format("t%02d stage %d sec %d pos %x",k,r16(0xB18A),r16(0xB18C),r16(0xB152))) end
shot("held")
for k=1,30 do joypad.set({["P1 A"]=true,["P1 B"]=true,["P1 C"]=true}) emu.frameadvance() end
for k=1,5 do wait(60) log(string.format("after %d stage %d sec %d pos %x",k,r16(0xB18A),r16(0xB18C),r16(0xB152))) end
shot("after")
