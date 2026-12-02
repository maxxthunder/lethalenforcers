-- Lethal Enforcers (Super Nintendo): the ported Game Genie codes checked with simulated gun fire in a real mission.
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py <folder>/snes_codes_gun.lua "roms/Lethal Enforcers (USA).sfc"
-- First line: REG='US'/'EU'/'JP', CODE=nil (control) or 'bullets', 'weapon', 'civilian', 'invincible', WEAPON=n (put
-- weapon n in $1FBC when firing starts, as a pickup would), MISSION (1-5, default 1),
-- SEED. Enters code 3, picks the mission with simulated gun shots (the gun-1 object written before $82BB3F reads it),
-- then fires with the pad for FRAMES frames and logs bullets ($1FC0), lives ($B2), $70 and how often each patched
-- instruction ran. Japan's bank-$82 code sits $0A later.
REG=REG or 'US' MISSION=MISSION or 1 FRAMES=FRAMES or 3600
local d=REG=='JP' and 0x0A or 0
local function rom(a) return ((a&0x7F0000)>>1)|(a&0x7FFF) end
-- [code] = {address, patched byte}: the USA codes 3CCE-C4AB, 6DBF-1FAC, 3CB2-446C and 6DC2-CF24; Europe has the bank-$82
-- ones at the same address and invincible 8 bytes later, like Japan
local e=REG=='US' and 0 or 8
local CODES={bullets={0x82A6FB+d,0xEA}, weapon={0x829917+d,0x80}, civilian={0x8298DA+d,0xEA}, invincible={0x84AAD7+e,0x80}}
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local hits={}
for k,c in pairs(CODES) do hits[k]=0
  emu.addMemoryCallback(function() hits[k]=hits[k]+1 end, emu.callbackType.exec, c[1], c[1], emu.cpuType.snes, emu.memType.snesMemory) end
if CODE then emu.write(rom(CODES[CODE][1]),CODES[CODE][2],emu.memType.snesPrgRom) end
local fire=nil
emu.addMemoryCallback(function()
  if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end
end, emu.callbackType.exec, 0x82BB3F+d, 0x82BB3F+d, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
math.randomseed(SEED or 1)
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
press({up=true},60)
for _,b in ipairs({"b","b","b","a","b","b","b","a","right","left"}) do press({[b]=true},3) end
shoot(8,0x20)
local P={{0x30,0x60},{0x80,0x60},{0xD0,0x60},{0x30,0xB0},{0x80,0xB0},{0xD0,0xB0}}
shoot(P[MISSION+1][1],P[MISSION+1][2])
wait(600)
at(function() print(string.format("start: mission %d $70 %d bullets %d lives %d",w(0xA0),w(0x70),w(0x1FC0),w(0xB2))) end)
-- fire with the pad: B (bit $8000 of the pad word $1DA2, read at $829A04) on port PORT (0 or 1), so the shot goes
-- through the routine that takes a bullet ($82A6DE); B is held 4 frames in every 20
PORT=PORT or 1
local pf=0
emu.addEventCallback(function() pf=pf+1 if firing then emu.setInput({b=(pf%20<4),left=(pf%40<20),right=(pf%40>=20)},PORT) end end, emu.eventType.inputPolled)
at(function() firing=true if CODE=='weapon' or WEAPON then emu.write(0x1FBC,WEAPON or 2,emu.memType.snesWorkRam) end end)
for i=1,FRAMES//20 do
  wait(20)
  if i%30==0 then at(function() local h={} for k,n in pairs(hits) do h[#h+1]=k.." "..n end table.sort(h)
    print(string.format("t%03d mission %d $70 %d bullets %d lives %d weapon %d | ran: %s",i,w(0xA0),w(0x70),w(0x1FC0),w(0xB2),w(0x1FBC),table.concat(h,", "))) end) end
end
at(function() shot((CODE or "ctl").."_"..REG) end)
