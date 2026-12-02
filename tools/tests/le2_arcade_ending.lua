-- Lethal Enforcers II (arcade): reach the ending with the debug section skip. STAGE SELECT off, so the stages run
-- in order and the ending comes when the section number wraps after $16 ($20C73C).
-- Per-frame state machine: pull the trigger every 30 frames outside play, coin + start every 600; in play, wait
-- 30 frames, shoot a picture, then press Service 1 with $D5A001 bit 5 cleared (the debug skip). Two assists, both
-- logged: if the tally's countdown ($C00006, substate 5) wraps because no player is in, set it to 1; and when the
-- section-0E quick-draw is lost (substate 1), carry on as a win would (substate 2). Pictures e01-e100 every 120
-- frames from the ending.
-- python D:/repos/nbajam/tools/emu/mame.py le2 <folder>/le2_arcade_ending.lua "<rompath>"
local sp=manager.machine.devices[":maincpu"].spaces["program"]
manager.machine.ioport.ports[":SYSTEM_DSW"].fields["Stage Select"].user_value=1
local sv2=false
_t=sp:install_read_tap(0xd5a000,0xd5a003,"sv2",function(off,data,mask) if sv2 and mask&0x00ff0000~=0 then data=data&~0x00200000 end return data end)
local gx,gy=field("Lightgun X"),field("Lightgun Y")
gx:set_value(math.floor((gx.minvalue+gx.maxvalue)/2)) gy:set_value(math.floor((gy.minvalue+gy.maxvalue)/2))
local trig,coin,start,svc=field("P1 Button 1"),field("Coin 1"),field("1 Player Start"),field("Service 1")
local function b(a) return sp:read_u8(a) end
local function st() return string.format("%02x %02x %02x %02x sec %02x pl %02x",b(0xc00000),b(0xc00001),b(0xc00002),b(0xc00003),b(0xc00022),b(0xc0002b)) end
local scr=manager.machine.screens[":screen"]
local function snap(name) local px,w,h=scr:pixels() local fh=io.open(OUT..name..".raw","wb") fh:write(string.pack("<I4I4",w,h)) fh:write(px) fh:close() end
local f,last,ending,inplay,n,shots=0,"",nil,0,0,0
everyframe=function() f=f+1
  local s=st() if s~=last then last=s log(string.format("f%d %s",f,s)) end
  for _,fl in ipairs({trig,coin,start,svc}) do fl:set_value(0) end sv2=false
  if f<1500 then return end
  if f==1500 then manager.machine.memory.regions[":maincpu"]:write_u8(0x2201fd,1) end
  local state,sub=b(0xc00002),b(0xc00003)
  if state==4 and sub==5 and sp:read_u16(0xc00006)>=0x8000 then log(string.format("f%d countdown wrapped, set to 1",f)) sp:write_u16(0xc00006,1) end
  -- assist: the quick-draw in section 0E can't be won by script; a loss enters substate 1 ("YOU LOSE", replay).
  -- Send it down the path a win takes instead (substate 2 with its countdown at 1: count the section, move on).
  if state==4 and sub==1 and b(0xc00022)==0x0e then log(string.format("f%d showdown loss turned into a win",f)) sp:write_u8(0xc00003,2) sp:write_u16(0xc00006,1) end
  if state==4 and sub==10 and not ending then ending=f log(string.format("f%d ENDING",f)) end
  if ending then
    if (f-ending)%120==0 then shots=shots+1 snap(string.format("e%02d",shots)) end
    if shots>=100 then manager.machine:exit() end
    return
  end
  if f>200000 then manager.machine:exit() end
  if b(0xc00001)==2 and state==3 then
    inplay=inplay+1
    if inplay==30 then n=n+1 snap(string.format("s%02d_%02x",n,b(0xc00022))) end
    if inplay>=40 and inplay<46 then sv2=true svc:set_value(1) end
    if inplay>=46 and inplay%600<6 then coin:set_value(1) end
    if inplay>=46 and inplay%600>=20 and inplay%600<26 then start:set_value(1) end
  else
    inplay=0
    if f%30<4 then trig:set_value(1) end
    if f%600>=10 and f%600<16 then coin:set_value(1) end
    if f%600>=30 and f%600<36 then start:set_value(1) end
  end
end
wait(250000)
