-- Lethal Enforcers (Super Nintendo, USA): reach the two stage events no coverage run fired.
-- MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py <folder>/snes_events.lua "roms/Lethal Enforcers (USA).sfc"
-- First line: MISSION (1-5) and SECT (0-3); WAVES = the wave to skip ahead to. Enters code 3, picks the
-- section and mission with simulated gun shots aimed at live enemies, holds lives ($B2) at 5, and sets $1D5A (the "wave done,
-- load the next" flag the game sets at $849587 when a wave runs out) every 300 frames until wave $A4 reaches WAVES. Logs the wave ($A4), and
-- every run of type $21's event-$0A code ($848A79), type $0D's event-$12 code ($848D58) and the two event handlers
-- ($82B115, $82C7F0), with shots 0-900 frames after the first run of each.
MISSION=MISSION or 5 SECT=SECT or 2 WAVES=WAVES or 3
local function w(a) return rd(a)+rd(a+1)*256 end
local function ww(a,v) emu.write(a,v&255,emu.memType.snesWorkRam) emu.write(a+1,(v>>8)&255,emu.memType.snesWorkRam) end
local fr,shotat,done=0,{},{}
for _,a in ipairs({0x848A79,0x848D58,0x82B115,0x82C7F0}) do
  emu.addMemoryCallback(function() if not done[a] then print(string.format("f%d ran %06X  mission %d section %d wave %d",fr,a,w(0xA0)+1,w(0xA2),w(0xA4))) end
    if not done[a] then done[a]=true for _,d in ipairs({0,30,120,240,480,900}) do shotat[#shotat+1]={fr+d,string.format("ev_%06X_%d",a,fr+d)} end table.sort(shotat,function(x,y) return x[1]<y[1] end) end end, emu.callbackType.exec, a, a, emu.cpuType.snes, emu.memType.snesMemory)
end
local fire=nil
emu.addMemoryCallback(function()
  emu.write(0xB2,5,emu.memType.snesWorkRam)
  if fire then ww(0x49A,fire[1]) ww(0x49E,fire[2]) ww(0x4B6,w(0x4B6)|1) fire=nil end
end, emu.callbackType.exec, 0x82BB3F, 0x82BB3F, emu.cpuType.snes, emu.memType.snesMemory)
function shoot(x,y) at(function() fire={x,y} end) wait(10) end
for i=1,40 do wait(30) press({start=true},2) end
wait(660)
press({up=true},60)
for _,b in ipairs({"b","b","b","a","b","b","b","a","right","left"}) do press({[b]=true},3) end
shoot(SECT*16+8,0x20)
local P={{0x30,0x60},{0x80,0x60},{0xD0,0x60},{0x30,0xB0},{0x80,0xB0},{0xD0,0xB0}}
shoot(P[MISSION+1][1],P[MISSION+1][2])
wait(600)
at(function() print(string.format("start: mission %d section %d wave %d",w(0xA0)+1,w(0xA2),w(0xA4))) end)
local left,lastw=WAVES,-1
for i=1,(FRAMES or 6000)//10 do
  at(function() fr=fr+10
    if w(0xA4)~=lastw then lastw=w(0xA4) print(string.format("f%d wave %d",fr,lastw)) end
    if left>0 and fr%300==0 and rd(0x1D5A)==0 and w(0xA4)<WAVES then emu.write(0x1D5A,1,emu.memType.snesWorkRam) end
    if #shotat>0 and fr>=shotat[1][1] then shot(shotat[1][2]) table.remove(shotat,1) end end)
  -- aim at a live enemy (slots $0AC0-$0CFF, $48 bytes each; type at +$14, x +$0A, y +$0E), else at random
  at(function() local live={} for b=0x0AC0,0x0CBF,0x48 do if w(b+0x14)~=0 then live[#live+1]=b end end
    if #live>0 then local b=live[math.random(#live)] fire={w(b+0x0A)&255,w(b+0x0E)&255}
    else fire={math.random(16,240),math.random(32,200)} end end)
  wait(9)
end
