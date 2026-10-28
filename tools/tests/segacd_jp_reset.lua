-- Lethal Enforcers (Sega CD / Mega-CD): A+B+C+Start in play. The US disc restarts (mode $18042 -> 0); the Japanese
-- disc keeps playing. Uses the stage-select run (SET=false) to reach a game. Set JP=true for the Japanese patch
-- offsets ($3C9AB, $3CA01); the Japanese disc needs the Japanese Mega-CD BIOS.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/segacd_jp_reset.lua "roms/Lethal Enforcers (Japan).chd"
SET=false
SET=SET==nil and true or SET
local function p16(a) return memory.read_u16_be(a,"CD PRG RAM") end
local last=""
local function chk() local k=p16(0x18042)..":"..p16(0x18044) if k~=last then log(emu.framecount().." "..k) last=k end end
for i=1,80 do for j=1,30 do wait(1) chk() end if p16(0x18042)==5 then break end if i>20 and i%3==0 then press({Start=true},2) end end
for j=1,240 do wait(1) chk() end
shot("menu") log("menu? "..last)
if JP then memory.write_u8(0x3c9ab,7,"CD PRG RAM") memory.write_u8(0x3ca01,7,"CD PRG RAM") else memory.write_u8(0x3c9ad,7,"CD PRG RAM") memory.write_u8(0x3ca03,7,"CD PRG RAM") end
press({Up=true},2) wait(10) press({Up=true},2) wait(10) shot("up2")
press({Start=true},2) for j=1,180 do wait(1) chk() end shot("opt")
if SET then
for k=1,5 do press({Down=true},2) wait(10) end
press({Right=true},2) wait(10) press({Right=true},2) wait(10) press({Down=true},2) wait(10) press({Right=true},2) wait(10)
end
log("stage "..p16(0x18092).." section "..p16(0x18094))
while p16(0x1807a)~=4 do press({Up=true},2) wait(10) end
press({Start=true},2) for j=1,240 do wait(1) chk() end shot("back")
press({Down=true},2) wait(10) press({Start=true},2)
for j=1,900 do wait(1) chk() end
shot("game") log("game stage "..p16(0x18092).." section "..p16(0x18094).." mode "..p16(0x18042))

log("before mode "..p16(0x18042))
for i=1,20 do joypad.set({["P1 A"]=true,["P1 B"]=true,["P1 C"]=true,["P1 Start"]=true}) emu.frameadvance() end
for j=1,300 do wait(1) chk() end shot("after_abcstart")
log("after A+B+C+Start mode "..p16(0x18042))
