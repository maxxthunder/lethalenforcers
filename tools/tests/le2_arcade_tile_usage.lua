-- Lethal Enforcers II (arcade): log every background tile code the K056832 shows. Append to mame_coverage.lua's
-- random input (SEED/PAT/START/APAT as there) and set OUTD; run without -debug, e.g. -str 1800. Every 20 frames it
-- reads the chip's video RAM (attr word, then code word, per tile), adds the tile bank (m_gx_tilebanks), and each
-- minute writes OUTD/use.txt (code, attr, minute first seen) and OUTD/pal_<minute>.bin (palette RAM).
-- STAGE SELECT on: manager.machine.ioport.ports[":SYSTEM_DSW"].fields["Stage Select"].user_value=0
local dev=manager.machine.devices[":k056832"]
local vr=emu.item(dev.items["0/m_videoram"])
local tb=emu.item(manager.machine.devices[":"].items["0/m_gx_tilebanks"])
local pal=manager.machine.memory.shares[":palette"]
local seen={}
local n=0
_use_sub=emu.add_machine_frame_notifier(function()
  n=n+1
  local m=n//3600
  if n%20==0 then
    for i=0,vr.count-2,2 do
      local code=vr:read(i+1) code=(code&0x1fff)|(tb:read((code&0xe000)>>13)<<13)
      if seen[code]==nil then seen[code]=string.format("%04x %d",vr:read(i),m) end
    end
  end
  if n%3600==0 then
    local f=io.open(OUTD.."use.txt","w") for c,a in pairs(seen) do f:write(string.format("%04x %s\n",c,a)) end f:close()
    local t={} for a=0,pal.size-1 do t[#t+1]=string.char(pal:read_u8(a)) end
    f=io.open(string.format("%spal_%03d.bin",OUTD,m),"wb") f:write(table.concat(t)) f:close()
  end
end)
