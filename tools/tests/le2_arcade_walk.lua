-- Lethal Enforcers II (arcade): walk the sections with the debug section skip. After boot it sets the debug flag
-- ($2201FD), coins up and starts with STAGE SELECT on. Each round waits out the title card, pulls the trigger, plays
-- PLAY frames with random shots (coin + start every 5 shots, for continues), then presses Service 1 while a read tap
-- clears $D5A001 bit 5 ($204102 then sets state 4 and the section ends). Logs every change of
-- "mode phase state substate sec" ($C00000-$C00003, $C00022). Shots r##a/r##b each round, end## after the last.
-- Append le2_arcade_tile_usage.lua (and set OUTD) to log the background tiles on the way.
-- python D:/repos/nbajam/tools/emu/mame.py le2 <folder>/le2_arcade_walk.lua "<rompath>"
N=N or 45 PLAY=PLAY or 1200
math.randomseed(SEED or 11)
local sp=manager.machine.devices[":maincpu"].spaces["program"]
manager.machine.ioport.ports[":SYSTEM_DSW"].fields["Stage Select"].user_value=0
local sv2=false
_t=sp:install_read_tap(0xd5a000,0xd5a003,"sv2",function(off,data,mask) if sv2 and mask&0x00ff0000~=0 then data=data&~0x00200000 end return data end)
local gx,gy=field("Lightgun X"),field("Lightgun Y")
local function aim(x,y) gx:set_value(math.floor(gx.minvalue+(gx.maxvalue-gx.minvalue)*x/288)) gy:set_value(math.floor(gy.minvalue+(gy.maxvalue-gy.minvalue)*y/224)) end
local function st() return string.format("%02x %02x %02x %02x sec %02x",sp:read_u8(0xc00000),sp:read_u8(0xc00001),sp:read_u8(0xc00002),sp:read_u8(0xc00003),sp:read_u8(0xc00022)) end
local frame,last=0,""
_w=emu.add_machine_frame_notifier(function() frame=frame+1 local s=st() if s~=last then last=s log(string.format("f%d %s",frame,s)) end end)
local function play(n) for k=1,n//60 do
  run(function() aim(math.random(20,268),math.random(20,200)) end) hold({"P1 Button 1"},4) wait(26)
  run(function() aim(math.random(20,268),math.random(20,200)) end) hold({"P1 Button 1"},4) wait(26)
  if k%5==0 then hold({"Coin 1"},4) wait(10) hold({"1 Player Start"},4) end end end
-- the flag only after boot: written earlier, the ROM check fails
wait(1500) run(function() manager.machine.memory.regions[":maincpu"]:write_u8(0x2201fd,1) end)
hold({"Coin 1"},6) wait(60) hold({"1 Player Start"},6) wait(240)
run(function() aim(47,95) end) wait(10) hold({"P1 Button 1"},6)
for i=1,N do
  wait(600) hold({"P1 Button 1"},6) wait(60) shot(string.format("r%02da",i))
  play(PLAY) shot(string.format("r%02db",i))
  run(function() sv2=true end) hold({"Service 1"},6) run(function() sv2=false end)
  wait(400) hold({"Coin 1"},4) wait(10) hold({"1 Player Start"},4)
end
for i=1,20 do wait(600) shot(string.format("end%02d",i)) end
