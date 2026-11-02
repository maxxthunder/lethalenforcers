-- Lethal Enforcers II (Genesis, USA/Europe): the new no damage (LV) and infinite credits (CR) codes as ROM patches.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_genesis_codes.lua "roms/Lethal Enforcers II - Gun Fighters (USA).md"
-- Put LV=true and/or CR=true on the first line (none = control). Patches at power-on with the checksum skip ($386), starts a
-- game and logs lives ($B0AE), credits ($B0A4, BCD) each second; presses Start when the continue countdown shows. BizHawk's
-- port 2 is a Justifier, so the menu is in gun mode and the pad cannot fire: ammo is tested in le2_genesis_ammo.lua (MAME).
client.SetSoundOn(false)
local P={[0x386]=0x6014}
if LV then P[0xEF6]=0x4A40 end
if CR then P[0x9F8]=0x4A40 end
for a,v in pairs(P) do memory.write_u16_be(a,v,"MD CART") end
wait(300)
for i=1,6 do press({Start=true},2) wait(60) end
for k=1,40 do
  for j=1,5 do press({B=true},2) wait(4) press({C=true},2) wait(4) end
  wait(30)
  log(string.format("t%02d lives %x credits %04x ammo %d",k,r16(0xB0AE),r16(0xB0A4),r16(0xB0BE)))
  if r16(0xB0AE)>=0x8000 and r16(0xB0AE)<0xFFFE then local c=r16(0xB0A4) press({Start=true},2) wait(30) log(string.format("  continue: credits %04x -> %04x, lives %x",c,r16(0xB0A4),r16(0xB0AE))) end
end
