-- Lethal Enforcers II (Genesis): the ending (script command $0E, $251E -> credits roller $9A74), reached two ways.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_genesis_ending.lua "roms/Lethal Enforcers II - Gun Fighters (USA).md"
-- First line: MODE=1 puts command $0E over stage 1-1's sound command ($A666, Europe $A66E with EU=true): the "view the
-- ending" code. MODE=2 starts on 5-5 and turns its "wait until the boss is dead" command (5-5 + $50) into empty command 4,
-- so the section ends by itself: results, ending, then stage 1 again. Both use no damage ($EF6). Logs the script
-- position and the command's sub-state ($B150) and takes a shot every 8 seconds.
client.SetSoundOn(false)
local function w(a,v) memory.write_u16_be(a,v,"MD CART") end
w(0x386,0x6014) w(0xEF6,0x4A40)
if MODE==1 then w(EU and 0xA66E or 0xA666,0x000E) else w(0x3CB0,5) w(0x3CB6,0xB15E) w(0x3CBA,5) w(0x3CBC,0xB18C) w(0xBAD4+0x50,0x0004) end
wait(300)
for i=1,6 do press({Start=true},2) wait(60) end
local last=""
for k=1,(SECS or 200) do
  wait(60)
  local s=string.format("st %d sec %d pos %x b150 %x",r16(0xB18A),r16(0xB18C),r16(0xB152),r16(0xB150))
  if s~=last then log(k.." "..s) last=s end
  if k%8==0 then shot(string.format("t%03d",k)) end
end
