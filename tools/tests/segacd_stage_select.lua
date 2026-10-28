-- Lethal Enforcers (Sega CD): the hidden STAGE/SECTION option rows. Patches the cursor limit (PRG-RAM $3C9AD, $3CA03: 5 -> 7),
-- sets stage 3 / section 1 in Options (SET=false is the control run), exits, and starts a 1P JOYPAD game.
-- EMUHAWK=K:\Emulators\Bizhawk\EmuHawk.exe python D:/repos/nbajam/tools/emu/bizhawk.py tools/tests/segacd_stage_select.lua "roms/Lethal Enforcers (USA).chd"
-- Title timing on the CD is touchy: Start every 90 frames from frame 630, stopping once mode ($18042) is 5.
SET=SET==nil and true or SET
local function p16(a) return memory.read_u16_be(a,"CD PRG RAM") end
local last=""
local function chk() local k=p16(0x18042)..":"..p16(0x18044) if k~=last then log(emu.framecount().." "..k) last=k end end
for i=1,80 do for j=1,30 do wait(1) chk() end if p16(0x18042)==5 then break end if i>20 and i%3==0 then press({Start=true},2) end end
for j=1,240 do wait(1) chk() end
shot("menu") log("menu? "..last)
memory.write_u8(0x3c9ad,7,"CD PRG RAM") memory.write_u8(0x3ca03,7,"CD PRG RAM")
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
