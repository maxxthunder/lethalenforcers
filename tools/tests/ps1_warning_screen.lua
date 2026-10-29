-- Lethal Enforcers I & II (USA, PlayStation): show the uncalled anti-piracy warning ($800268C4).
-- Run: python D:/repos/nbajam/tools/emu/bizhawk.py ps1_warning_screen.lua "roms/Lethal Enforcers I & II (USA).chd"
-- Points the boot code's Konami logo call (jal $800F1DA4 at $80026D10) at the warning routine instead, as the
-- GameShark code 80026D10 9A31 / 80026D12 0C00 does. The warning shows around frames 1350-1500, then the game goes on.
DOMAIN="MainRAM"
client.SetSoundOn(false)
for f=1,2400 do
  if memory.read_u32_le(0x26D10,DOMAIN)==0x0C03C769 then memory.write_u32_le(0x26D10,0x0C009A31,DOMAIN) end
  emu.frameadvance()
  if f%150==0 then shot(string.format("w%04d",f)) end
end
