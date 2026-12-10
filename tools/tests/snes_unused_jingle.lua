-- Lethal Enforcers (SNES, USA): record effect $3C, the synth jingle nothing plays (sound.md). Effects are queued
-- by writing the ID at $4200 + tail ($60) and moving the tail on, as JSL $808422 does. $EF goes first, then $3C at
-- frame 521. Effect $34 (SIREN) queued the same way stays silent.
-- DUMP=<folder>/fx.wav DUMPLEN=1000 python D:/repos/nbajam/tools/emu/bizhawk.py <folder>/snes_unused_jingle.lua "<rom>.sfc"
client.SetSoundOn(false)
DOMAIN="WRAM"
local function fx(id)
  local t=memory.read_u8(0x60,"WRAM")
  memory.write_u8(0x4200+t,id,"WRAM")
  memory.write_u8(0x60,(t+1)%256,"WRAM")
  log(string.format("frame %d fx %02X",emu.framecount(),id))
end
wait(400)
fx(0xEF) wait(120)
fx(0x3C) wait(300)
