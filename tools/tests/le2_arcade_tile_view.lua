-- Lethal Enforcers II (arcade): have the game draw any range of background tiles, 36 wide (scenes are stored as
-- rectangles of consecutive codes, one 288-pixel screen wide). Set ATTR (attr word, picks the palette) and BLOCKS
-- (first codes) on the first line. Overwrites every page of the K056832 video RAM and the tile banks, then shoots.
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py le2 tools/tests/le2_arcade_tile_view.lua "roms;<folder with konamigx.zip>"
ATTR = ATTR or 0
BLOCKS = BLOCKS or {0x17fff}
local dev=manager.machine.devices[":k056832"]
local vr=emu.item(dev.items["0/m_videoram"])
local tb=emu.item(manager.machine.devices[":"].items["0/m_gx_tilebanks"])
local BASE=0
function fill()
  local B=BASE>>13
  for k=0,7 do tb:write(k,B+k) end
  for p=0,(vr.count//4096)-1 do
    for e=0,2047 do
      local r,c=e//64,e%64
      local x=BASE+r*36+(c%36)
      vr:write(p*4096+2*e,ATTR) vr:write(p*4096+2*e+1,(((x>>13)-B)<<13)|(x&0x1fff))
    end
  end
end
wait(1500)
for _,b in ipairs(BLOCKS) do
  run(function() BASE=b end)
  for i=1,12 do run(fill) wait(1) end
  shot(string.format("b%05x",b))
end
