-- Lethal Enforcers (arcade): record the two songs nothing plays, $CA and $CB (sound.md). At frame 200 the
-- (command, 0) pair goes into the main CPU's sound ring ($2104-$213F, write pointer $2100); once the sender
-- (STD $48C6 at $8975) has passed it on (read pointer $2102 reaches it), its BEQ at file $3896A becomes BRA, so the
-- game sends nothing else. Logs when that happens. Set CMD at the top for the other song (default $CA).
-- python D:/repos/nbajam/tools/emu/mame.py lethalen <folder>/arcade_unused_songs.lua "<rompath>" -wavwrite <folder>/song.wav
CMD=CMD or 0xCA
local sp=manager.machine.devices[":maincpu"].spaces["program"]
local rg=manager.machine.memory.regions[":maincpu"]
local hold
wait(200)
run(function()
  local wp=sp:read_u8(0x2100)*256+sp:read_u8(0x2101)
  sp:write_u8(wp,CMD) sp:write_u8(wp+1,0)
  wp=wp+2 if wp>0x213F then wp=0x2104 end
  sp:write_u8(0x2100,wp>>8) sp:write_u8(0x2101,wp&255) hold=wp
  log(string.format("queued %02X at frame %d",CMD,manager.machine.screens[":screen"]:frame_number()))
  everyframe=function()
    if hold and sp:read_u8(0x2102)*256+sp:read_u8(0x2103)==hold then
      rg:write_u8(0x3896a,0x20) hold=nil log("sender stopped at frame "..manager.machine.screens[":screen"]:frame_number())
    end
  end
end)
wait(60*15)
