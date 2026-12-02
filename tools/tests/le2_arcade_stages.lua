-- Lethal Enforcers II (arcade, le2): play one stage from the STAGE SELECT screen and log which object kinds it uses.
-- Append to mame_coverage.lua (SEED/PAT/START/APAT as there, plus STAGE 1-5 and OUTD), optionally followed by
-- le2_arcade_tile_usage.lua; run without -debug (the read tap does not survive debugger mode). Turns the STAGE SELECT
-- DIP on, aims the guns at panel STAGE for the first 50 s, holds $C00006 at 3 after boot (not during the
-- RAM test; it was taken for P1's lives, but it's the end-of-section countdown, see le2_arcade_walk.lua), and writes OUTD/kinds.txt (kind, minute first used) and a snapshot each minute.
manager.machine.ioport.ports[":SYSTEM_DSW"].fields["Stage Select"].user_value=0
local P={{47,95},{140,95},{235,95},{95,165},{185,165}}
local gx,gy={}, {}
for _,port in pairs(manager.machine.ioport.ports) do for name,fld in pairs(port.fields) do
  if name:match("^Lightgun X") then gx[#gx+1]=fld elseif name:match("^Lightgun Y") then gy[#gy+1]=fld end end end
local sp=manager.machine.devices[":maincpu"].spaces["program"]
local kinds,fr={},0
_kt=sp:install_read_tap(0x2254a4,0x2254a4+67*12-1,"kinds",function(off,data,mask)
  local k=(off-0x2254a4)//12 if fr>1500 and kinds[k]==nil then kinds[k]=fr//3600 end return data end)
_st_sub=emu.add_machine_frame_notifier(function()
  fr=fr+1
  if fr>1500 then sp:write_u8(0xc00006,3) end
  if fr<3000 then
    for _,f in ipairs(gx) do f:set_value(math.floor(f.minvalue+(f.maxvalue-f.minvalue)*P[STAGE][1]/288)) end
    for _,f in ipairs(gy) do f:set_value(math.floor(f.minvalue+(f.maxvalue-f.minvalue)*P[STAGE][2]/224)) end
  end
  if fr%3600==0 then local o=io.open(OUTD.."kinds.txt","w") for k,m in pairs(kinds) do o:write(string.format("%02x %d\n",k,m)) end o:close()
    manager.machine.video:snapshot() end
end)
