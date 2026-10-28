-- Run: MESEN=K:\Emulators\Mesen\Mesen.exe python D:/repos/nbajam/tools/emu/mesen.py snes_coverage.lua "roms/Lethal Enforcers (USA).sfc"
-- Set SEED and FRAMES on the first line (e.g. SEED=1 FRAMES=6000); Mesen crashed on single runs above about 6,000 frames.
-- SNES code coverage: every executed address with its M/X flags, under random pad input.
local seen={}
emu.addMemoryCallback(function(addr)
  if seen[addr]==nil then local st=emu.getState() seen[addr]=st["cpu.ps"] or -1 end
end, emu.callbackType.exec, 0x000000, 0xFFFFFF, emu.cpuType.snes, emu.memType.snesMemory)
math.randomseed(SEED or 1)
local B={"a","b","x","y","l","r","up","down","left","right","start","select"}
wait(600)
for i=1,(FRAMES or 30000)//12 do
  local s={}
  for k=1,math.random(0,3) do local b=B[math.random(1,#B)] if b~="select" or math.random()<0.2 then s[b]=true end end
  for j=1,math.random(2,10) do q[#q+1]=s end
  wait(math.random(1,8))
end
at(function()
  local t={} for a,ps in pairs(seen) do t[#t+1]=string.format("%06x:%d",a,ps) end
  for i=1,#t,1500 do print("COV "..table.concat(t," ",i,math.min(i+1499,#t))) end
end)
