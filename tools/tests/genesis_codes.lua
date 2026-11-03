-- Lethal Enforcers (Genesis, USA/Japan): the new NO DAMAGE (ND), infinite credits (CR) and infinite ammo (AM) codes as ROM patches.
-- Europe: add EU=true (the code sits $34 later; RAM is the same).
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/genesis_codes.lua "roms/Lethal Enforcers (USA).md"
-- Put ND=true, CR=true and/or AM=true on the first line (none = control). Patches at power-on with the checksum skip ($384),
-- starts a 1P joypad game, fires B and logs lives ($A09F), credits ($A094) and ammo ($A0AE); continues when offered.
client.SetSoundOn(false)
local d=EU and 0x34 or 0
local P={[0x384]=0x6014}
if ND then P[0x43D0+d]=0x7000 P[0x44A6+d]=0x7000 end
if CR then P[0x415E+d]=0x4A40 end
if AM then P[0x4568+d]=0x4A78 P[0x463C+d]=0x4A78 end
for a,v in pairs(P) do memory.write_u16_be(a,v,"MD CART") end
local f=0
while r16(0xa042)~=5 and f<3000 do if f%90==0 then press({Start=true},2) else wait(1) end f=f+1 end
wait(120) press({Down=true},2) wait(10) press({Start=true},2) wait(300)
for k=1,40 do
  for j=1,6 do press({B=true},2) wait(6) end
  wait(40)
  log(string.format("t%02d lives %02x credits %04x ammo %d gun %d p190 %02x",k,r8(0xA09F),r16(0xA094),r16(0xA0AE),r16(0xA0AA),r8(0xA190)))
  if r8(0xA190)==0x50 or r8(0xA09F)==0 then for i=1,2 do press({Start=true},2) wait(20) end end
end
shot("end")
