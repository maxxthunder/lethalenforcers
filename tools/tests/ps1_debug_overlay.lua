-- Lethal Enforcers I & II (USA, PlayStation): force the dormant debug flag on and let the attract demo run.
-- Run: python D:/repos/nbajam/tools/emu/bizhawk.py ps1_debug_overlay.lua "roms/Lethal Enforcers I & II (USA).chd"
-- The flag is gp+0 ($8006C1C4); no code writes it, so it's set every frame after boot. Shot f6000 is in the demo.
DOMAIN="MainRAM"
client.SetSoundOn(false)
for f=1,6000 do
  if f>900 then memory.write_u32_le(0x6c1c4,1,DOMAIN) end
  emu.frameadvance()
  if f%1000==0 then shot("f"..f) end
end
log("debug="..memory.read_u32_le(0x6c1c4,DOMAIN))
