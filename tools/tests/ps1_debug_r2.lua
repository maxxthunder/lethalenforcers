-- Lethal Enforcers I & II (USA, PlayStation): give the debug overlay its R2 switch back.
-- Run: python D:/repos/nbajam/tools/emu/bizhawk.py ps1_debug_r2.lua "roms/Lethal Enforcers I & II (USA).chd"
-- Writes a handler over the uncalled \IMAGE.RAM dumper ($800100C4): when R2 (bit 1 of the pad byte $8006D03B, active
-- low) goes down, it flips debug (gp+0, $8006C1C4), reloads a1 from it and jumps on to the frame swap ($80037118).
-- The 13 frame-swap calls that pass debug in a1 are pointed at the handler. The executable loads in pieces, so both
-- are re-applied every frame. In the attract demo, R2 turns the overlay on and a second press turns it off.
DOMAIN="MainRAM"
client.SetSoundOn(false)
local CODE={0x3C088007,0x9109D03B,0x3C0A8001,0x914B0124,0xA1490124,0x31290002,0x15200007,0x316B0002,0x11600005,0,
            0x8F8C0000,0,0x398C0001,0xAF8C0000,0x8F850000,0x0800DC46,0}
local SITES={0x1B9D8,0x1FAB0,0x21E2C,0x237A8,0x243B4,0x243C0,0x245A4,0x29BF8,0x29C0C,0x2C070,0x32AB4,0x32AC8,0x35E3C}
function hold(b,n) for i=1,n do
  if memory.read_u32_le(0x100C4,DOMAIN)==0x27BDFFE0 then for k,w in ipairs(CODE) do memory.write_u32_le(0x100C4+4*(k-1),w,DOMAIN) end end
  for _,a in ipairs(SITES) do if memory.read_u32_le(a,DOMAIN)==0x0C00DC46 then memory.write_u32_le(a,0x0C004031,DOMAIN) end end
  joypad.set(b) emu.frameadvance() end end
hold({},5600) shot("r0")
hold({["P1 R2"]=true},6) hold({},120) shot("r1") log("after R2: debug="..memory.read_u32_le(0x6C1C4,DOMAIN))
hold({},300)
hold({["P1 R2"]=true},6) hold({},120) shot("r2") log("after R2 again: debug="..memory.read_u32_le(0x6C1C4,DOMAIN))
