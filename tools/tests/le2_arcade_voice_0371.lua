-- Lethal Enforcers II (arcade): record voice $0371, which nothing sends, or one of the four it sits among in the
-- random-pick table at $220668 ($0370, $0372, $0373, $0378) (sound.md). At frame 600 a (command, $08) entry goes into
-- the sound queue (4-byte entries from $C00036, write pointer $C0002E); the pointer is then held there every frame, so
-- the game's own sounds are dropped. Set VOICE at the top (default $0371; 0 queues nothing, the control run).
-- python D:/repos/nbajam/tools/emu/mame.py le2 <folder>/le2_arcade_voice_0371.lua "<rompath>" -wavwrite <folder>/voice.wav
VOICE=VOICE or 0x0371
local sp=manager.machine.devices[":maincpu"].spaces["program"]
local hold
wait(600)
run(function()
  local wp=sp:read_u32(0xC0002E)
  if VOICE>0 then sp:write_u16(wp,VOICE) sp:write_u8(wp+2,8) wp=wp+4 if wp>=0xC000F6 then wp=0xC00036 end end
  sp:write_u32(0xC0002E,wp) hold=wp
  log(string.format("queued %04X",VOICE))
  everyframe=function() sp:write_u32(0xC0002E,hold) end
end)
wait(300)
