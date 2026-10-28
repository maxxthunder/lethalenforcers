-- Lethal Enforcers II: The Western (Japan, Mega-CD): code 1 (level select) is never accepted, code 2 (blood) is.
-- Needs the Japanese Mega-CD BIOS. Its Start opens the CD player; A then Start boots the disc.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/le2_segacd_jp_codes.lua "roms/Lethal Enforcers II - The Western (Japan).chd"
client.SetSoundOn(false)
local function p16(a) return memory.read_u16_be(a,"CD PRG RAM") end
local C1={"Up","Up","Down","Down","Left","Right","Left","Right","A","B","C"}
local C2={"A","C","B","B","Up","Up","Up","Left","Left","A","B","C","C"}
local function try(code,flag)
  for t=1,40 do
    memory.write_u16_be(0x9460,0,"CD PRG RAM") for i=0,15 do memory.write_u8(0x9462+i,0,"CD PRG RAM") end
    for _,b in ipairs(code) do press({[b]=true},3) end
    wait(10)
    if p16(flag)==1 then return t end
    wait(60)
  end
  return 0
end
wait(400) press({Start=true},4) wait(200) shot("cdp") press({A=true},4) wait(300) press({Start=true},4) wait(1500) shot("title")
log("code1 tries->"..try(C1,0xb916).." $B916="..p16(0xb916))
log("code2 tries->"..try(C2,0xb918).." $B918="..p16(0xb918))
shot("title2")
