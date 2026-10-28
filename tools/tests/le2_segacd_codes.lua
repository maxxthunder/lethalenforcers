-- Lethal Enforcers II (Sega CD): the two title-screen codes (DEMO1.BIN $217C0 / $217D0, checked at $21756).
-- Code 1 (Up Up Down Down Left Right Left Right A B C) sets PRG-RAM $B916 (level select, known).
-- Code 2 (A C B B Up Up Up Left Left A B C C) sets PRG-RAM $B918.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_segacd_codes.lua "roms/Lethal Enforcers II - Gun Fighters (USA).chd"
-- The buffer ($9462, count $9460) holds 16 presses and must start empty, so each try clears it first.
local function p16(a) return memory.read_u16_be(a,"CD PRG RAM") end
local C2={"A","C","B","B","Up","Up","Up","Left","Left","A","B","C","C"}
wait(900)
for t=1,40 do
  memory.write_u16_be(0x9460,0,"CD PRG RAM") for i=0,15 do memory.write_u8(0x9462+i,0,"CD PRG RAM") end
  for _,b in ipairs(C2) do press({[b]=true},3) end
  wait(10)
  if p16(0xb918)==1 then break end
  wait(60)
end
log("frame "..emu.framecount().." $B918="..p16(0xb918))
