-- LE2 stages in the 19 January 1997 build. Rebuild the disc with short directory records (tools/mkpsx.py --span,
-- see docs/playstation.md), then: python D:/repos/nbajam/tools/emu/bizhawk.py ps1_jan19_le2.lua le0119.cue
-- Picks LE2, aims at STAGE on the stage select and fires. The Hide-Out's 60-file sprite folder needs libcd to read
-- two directory sectors, so the patch below (into free RAM at $801F0000) is applied for every stage.
STAGE = "bank"   -- bank, saloon, train or hideout
DOMAIN="MainRAM"
client.SetSoundOn(false)
local AIM = { bank={"Left",28,"Up",6}, saloon={"Right",28,"Up",6}, train={"Left",22,"Down",19}, hideout={"Right",7,"Down",19} }
function hold(b,n) for i=1,n do joypad.set(b) emu.frameadvance() end end
hold({},3000)
for a,v in pairs({[0x4CE20]=0x34040002,[0x4CE48]=0x3C10801F,[0x4CE4C]=0x26100000,[0x4D010]=0x3C02801F,[0x4D014]=0x24421000}) do
  memory.write_u32_le(a,v,DOMAIN)
end
hold({["P1 D-Pad Right"]=true},40) hold({["P1 R1"]=true},4) hold({},800)      -- LE2 cabinet
hold({["P1 Start"]=true},4) hold({},300) hold({["P1 Start"]=true},4) hold({},400) shot("select")
local a = AIM[STAGE]
hold({["P1 D-Pad "..a[1]]=true},a[2]) hold({["P1 D-Pad "..a[3]]=true},a[4]) hold({["P1 R1"]=true},4)
for k=1,8 do for j=1,10 do hold({["P1 R1"]=true},3) hold({},27) end shot(STAGE..k) end
