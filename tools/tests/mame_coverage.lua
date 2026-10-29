-- MAME code coverage under random input. Run with -debug -debugscript (trace file,maincpu,noloop / go) and
-- -autoboot_script this file, with SEED, PAT (Lua pattern for the input fields to press) and START (field name pressed
-- more often, to get through menus) set on the first lines; POKES={[addr]=byte,...} is written every frame (e.g. lives,
-- so random play goes on through the stages). Read the trace with tools/tracecov.py.
math.randomseed(SEED or 1)
local space = manager.machine.devices[CPUTAG or ":maincpu"].spaces["program"]
local f, start, aim = {}, {}, {}
for _, port in pairs(manager.machine.ioport.ports) do
  for name, fld in pairs(port.fields) do
    if fld.is_analog then if APAT and name:match(APAT) then aim[#aim + 1] = fld end
    elseif (START or ""):find(name, 1, true) then start[#start + 1] = fld
    elseif name:match(PAT) then f[#f + 1] = fld end
  end
end
-- START may list several fields (e.g. "Coin 1,1 Player Start"); APAT aims light guns at random
local held, left = {}, 0
local function step()
  for a, v in pairs(POKES or {}) do space:write_u8(a, v) end
  if left > 0 then left = left - 1 return end
  for _, fld in ipairs(held) do fld:set_value(0) end
  held = {}
  if math.random() < 0.6 then
    for k = 1, math.random(1, 3) do held[#held + 1] = f[math.random(1, #f)] end
    if #start > 0 and math.random() < 0.08 then held[#held + 1] = start[math.random(1, #start)] end
  end
  for _, fld in ipairs(aim) do fld:set_value(math.random(fld.minvalue, fld.maxvalue)) end
  for _, fld in ipairs(held) do fld:set_value(1) end
  left = math.random(2, 12)
end
_cov_sub = emu.add_machine_frame_notifier(step)
